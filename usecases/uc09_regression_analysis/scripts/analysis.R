read_sample <- function(path) {
  if (!file.exists(path)) stop("Missing input: ", path)
  fields <- c("store_id", "split", "visitors", "staff_hours", "orders")
  widths <- count.fields(path, sep = ",", quote = '"', comment.char = "")
  if (length(widths) < 2 || anyNA(widths) || any(widths != length(fields))) {
    stop("Empty or malformed input.")
  }
  x <- read.csv(path, colClasses = "character", check.names = FALSE,
                fileEncoding = "UTF-8", fill = FALSE)
  if (anyDuplicated(names(x)) || !setequal(names(x), fields)) stop("Invalid header.")
  x[] <- lapply(x, trimws)
  if (anyNA(x) || any(x == "") || any(x == "NA")) stop("Missing value.")
  if (anyDuplicated(x$store_id)) stop("Duplicate ID.")
  for (key in c("visitors", "staff_hours", "orders")) {
    if (any(!grepl("^[0-9]+$", x[[key]]))) stop("Invalid number: ", key)
    x[[key]] <- as.numeric(x[[key]])
    if (any(!is.finite(x[[key]]) | x[[key]] > 1e9)) stop("Number out of range.")
  }
  x
}

analyze <- function(path = "data/sample.csv") {
  x <- read_sample(path)
  if (!all(x$split %in% c("train", "test"))) stop("Invalid split.")
  train <- subset(x, split == "train")
  test <- subset(x, split == "test")
  if (nrow(train) < 5 || !nrow(test)) stop("Need at least five training stores and one test store.")
  if (sd(train$orders) == 0) stop("Training orders must vary.")
  simple <- lm(orders ~ visitors, data = train)
  multiple <- lm(orders ~ visitors + staff_hours, data = train)
  if (multiple$rank != 3) stop("Training predictors are linearly dependent.")
  if (sigma(multiple) < 1e-10) stop("Perfect fit. Use a sample with residual variation.")

  # Holdout outcomes enter the evaluation only after model fitting.
  interval <- predict(multiple, newdata = test, interval = "prediction", level = 0.95)
  predictions <- data.frame(store_id = test$store_id, actual = test$orders,
                            baseline = mean(train$orders), simple = predict(simple, test),
                            multiple = interval[, "fit"], lower = interval[, "lwr"],
                            upper = interval[, "upr"], row.names = NULL)
  metrics <- do.call(rbind, lapply(c("baseline", "simple", "multiple"), function(model) {
    error <- predictions$actual - predictions[[model]]
    data.frame(model, mae = mean(abs(error)), rmse = sqrt(mean(error^2)))
  }))
  ci <- confint(multiple)
  coefficients <- data.frame(term = names(coef(multiple)), estimate = coef(multiple),
                             lower = ci[, 1], upper = ci[, 2], row.names = NULL)
  residuals <- data.frame(store_id = train$store_id, fitted = fitted(multiple),
                          residual = resid(multiple), row.names = NULL)
  list(summary = metrics, coefficients = coefficients, predictions = predictions,
       residuals = residuals)
}

export_results <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) stop("Cannot create output.")
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
