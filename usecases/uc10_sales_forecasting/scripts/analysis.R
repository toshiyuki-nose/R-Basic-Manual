read_sample <- function(path) {
  if (!file.exists(path)) stop("Missing input: ", path)
  fields <- c("month", "sales_jpy")
  widths <- count.fields(path, sep = ",", quote = '"', comment.char = "")
  if (length(widths) < 2 || anyNA(widths) || any(widths != length(fields))) {
    stop("Empty or malformed input.")
  }
  x <- read.csv(path, colClasses = "character", check.names = FALSE,
                fileEncoding = "UTF-8", fill = FALSE)
  if (anyDuplicated(names(x)) || !setequal(names(x), fields)) stop("Invalid header.")
  x[] <- lapply(x, trimws)
  if (anyNA(x) || any(x == "") || any(x == "NA")) stop("Missing value.")
  if (anyDuplicated(x$month)) stop("Duplicate ID.")
  for (key in c("sales_jpy")) {
    if (any(!grepl("^[0-9]+$", x[[key]]))) stop("Invalid number: ", key)
    x[[key]] <- as.numeric(x[[key]])
    if (any(!is.finite(x[[key]]) | x[[key]] > 1e9)) stop("Number out of range.")
  }
  x
}

# Fit on the past only. The factor represents recurring calendar-month effects.
forecast_next <- function(history, horizon) {
  n <- nrow(history)
  history$trend <- seq_len(n)
  history$season <- factor(substr(history$month, 6, 7))
  fit <- lm(sales_jpy ~ trend + season, data = history)
  months <- seq(as.Date(paste0(history$month[n], "-01")), by = "month",
                length.out = horizon + 1)[-1]
  future <- data.frame(trend = n + seq_len(horizon),
                       season = factor(format(months, "%m"), levels = levels(history$season)))
  pred <- predict(fit, future, interval = "prediction", level = 0.95)
  data.frame(month = format(months, "%Y-%m"), forecast = pred[, "fit"],
             lower = pred[, "lwr"], upper = pred[, "upr"], row.names = NULL)
}

analyze <- function(path = "data/sample.csv") {
  x <- read_sample(path)
  dates <- as.Date(paste0(x$month, "-01"), format = "%Y-%m-%d")
  if (anyNA(dates) || any(format(dates, "%Y-%m") != x$month)) stop("Invalid month.")
  x <- x[order(dates), ]
  n <- nrow(x)
  if (n < 36) stop("Need at least 36 months.")
  if (!all(sort(dates) == seq(min(dates), by = "month", length.out = n))) {
    stop("Missing calendar month.")
  }

  train <- head(x, -12)
  check <- forecast_next(train, 12)
  check$actual <- tail(x$sales_jpy, 12)
  check$seasonal_naive <- tail(train$sales_jpy, 12)
  metrics <- do.call(rbind, lapply(c("seasonal_naive", "forecast"), function(model) {
    error <- check$actual - check[[model]]
    data.frame(model, mae_jpy = mean(abs(error)), rmse_jpy = sqrt(mean(error^2)))
  }))
  # Refit only after scoring the untouched final year.
  list(summary = metrics, backtest = check, future = forecast_next(x, 6))
}

export_results <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) stop("Cannot create output.")
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
