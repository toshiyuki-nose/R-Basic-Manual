read_sample <- function(path) {
  if (!file.exists(path)) stop("Missing input: ", path)
  fields <- c("date", "planned_ads_jpy", "promotion", "sales_jpy")
  widths <- count.fields(path, sep = ",", quote = '"', comment.char = "")
  if (length(widths) < 2 || anyNA(widths) || any(widths != length(fields))) {
    stop("Empty or malformed input.")
  }
  x <- read.csv(path, colClasses = "character", check.names = FALSE,
                fileEncoding = "UTF-8", fill = FALSE)
  if (anyDuplicated(names(x)) || !setequal(names(x), fields)) stop("Invalid header.")
  x[] <- lapply(x, trimws)
  if (anyNA(x) || any(x == "") || any(x == "NA")) stop("Missing value.")
  if (anyDuplicated(x$date)) stop("Duplicate date.")
  dates <- as.Date(x$date, format = "%Y-%m-%d")
  if (anyNA(dates) || any(format(dates, "%Y-%m-%d") != x$date)) stop("Invalid date.")
  x$date <- dates
  x <- x[order(x$date), ]
  if (any(diff(as.numeric(x$date)) != 1)) stop("Missing calendar day.")
  for (key in fields[-1]) {
    if (any(!grepl("^[0-9]{1,9}$", x[[key]]))) stop("Invalid number: ", key)
    x[[key]] <- as.numeric(x[[key]])
  }
  x
}

analyze <- function(path = "data/sample.csv") {
  x <- read_sample(path)
  if (!all(x$promotion %in% 0:1)) stop("Invalid promotion.")
  if (nrow(x) < 90) stop("Need at least 90 days.")
  if (dir.exists("local-library/xgboost")) loadNamespace("xgboost", lib.loc = "local-library")
  if (!requireNamespace("xgboost", quietly = TRUE)) stop("Run scripts/setup.R first.")
  # Only use information known before the sales day.
  x$weekend <- as.integer(as.integer(format(x$date, "%u")) >= 6)
  features <- c("planned_ads_jpy", "promotion", "weekend")
  training <- head(x, -30)
  test <- tail(x, 30)
  if (sd(training$sales_jpy) == 0) stop("Training sales must vary.")
  matrix_for <- function(d) as.matrix(d[features])
  data <- xgboost::xgb.DMatrix(matrix_for(training), label = training$sales_jpy, nthread = 1)
  fit <- xgboost::xgb.train(data = data, nrounds = 60, verbose = 0,
    params = list(objective = "reg:squarederror", eta = 0.10, max_depth = 3L,
                  nthread = 1L, seed = 16L, tree_method = "hist"))
  scores <- data.frame(date = test$date, actual = test$sales_jpy,
                       baseline = mean(training$sales_jpy),
                       xgboost = predict(fit, matrix_for(test)))
  metrics <- do.call(rbind, lapply(c("baseline", "xgboost"), function(key) {
    err <- scores$actual - scores[[key]]
    data.frame(model = key, mae_jpy = mean(abs(err)), rmse_jpy = sqrt(mean(err^2)))
  }))
  list(summary = metrics, predictions = scores)
}

export_results <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) stop("Cannot create output.")
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
