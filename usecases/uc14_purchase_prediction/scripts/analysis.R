read_sample <- function(path) {
  if (!file.exists(path)) stop("Missing input: ", path)
  fields <- c("customer_id", "split", "visits", "cart_items", "days_since_visit", "purchased")
  widths <- count.fields(path, sep = ",", quote = '"', comment.char = "")
  if (length(widths) < 2 || anyNA(widths) || any(widths != length(fields))) {
    stop("Empty or malformed input.")
  }
  x <- read.csv(path, colClasses = "character", check.names = FALSE,
                fileEncoding = "UTF-8", fill = FALSE)
  if (anyDuplicated(names(x)) || !setequal(names(x), fields)) stop("Invalid header.")
  x[] <- lapply(x, trimws)
  if (anyNA(x) || any(x == "") || any(x == "NA")) stop("Missing value.")
  if (anyDuplicated(x$customer_id)) stop("Duplicate ID.")
  for (key in c("visits", "cart_items", "days_since_visit", "purchased")) {
    if (any(!grepl("^[0-9]+$", x[[key]]))) stop("Invalid number: ", key)
    x[[key]] <- as.numeric(x[[key]])
    if (any(!is.finite(x[[key]]) | x[[key]] > 1e9)) stop("Number out of range.")
  }
  x
}

# Evaluate positive-class probabilities. AUC uses average ranks for ties.
evaluate <- function(actual, probability, model, threshold = 0.5) {
  stopifnot(length(actual) == length(probability), all(is.finite(probability)),
            all(probability >= 0 & probability <= 1))
  positive <- probability >= threshold
  tp <- sum(positive & actual == 1)
  fp <- sum(positive & actual == 0)
  tn <- sum(!positive & actual == 0)
  fn <- sum(!positive & actual == 1)
  n1 <- tp + fn
  n0 <- tn + fp
  auc <- if (n1 * n0 > 0) {
    (sum(rank(probability)[actual == 1]) - n1 * (n1 + 1) / 2) / (n1 * n0)
  } else NA_real_
  data.frame(model, threshold, tp, fp, tn, fn, accuracy = mean(positive == actual),
             precision = if (tp + fp > 0) tp / (tp + fp) else NA_real_,
             recall = if (n1 > 0) tp / n1 else NA_real_,
             f1 = if (2*tp + fp + fn > 0) 2*tp / (2*tp + fp + fn) else NA_real_,
             auc, brier = mean((probability - actual)^2))
}

analyze <- function(path = "data/sample.csv") {
  x <- read_sample(path)
  if (!all(x$split %in% c("train", "test"))) stop("Invalid split.")
  if (!all(x$purchased %in% 0:1)) stop("Expected binary outcomes.")
  x <- x[order(x$customer_id), ]
  train <- subset(x, split == "train")
  test <- subset(x, split == "test")
  if (!nrow(test) || nrow(train) < 20 || length(unique(train$purchased)) < 2) {
    stop("Need two training classes, 20 training rows and a test set.")
  }
  baseline <- rep(mean(train$purchased), nrow(test))
  fit <- glm(purchased ~ visits + cart_items + days_since_visit,
             data = train, family = binomial())
  if (!fit$converged || anyNA(coef(fit)) || fit$boundary) stop("Unstable logistic fit.")
  prob <- unname(predict(fit, newdata = test, type = "response"))
  actual <- test$purchased
  cutoffs <- do.call(rbind, lapply(c(0.3,0.5,0.7), function(t) {
    evaluate(actual, prob, "logistic", t)
  }))
  predictions <- data.frame(customer_id = test$customer_id, actual, baseline,
                            probability = prob, predicted = as.integer(prob >= 0.5))
  coefficients <- data.frame(term = names(coef(fit)), log_odds = unname(coef(fit)),
                             odds_ratio = exp(unname(coef(fit))))
  list(summary = rbind(evaluate(actual, baseline, "baseline"), cutoffs[2, ]),
       coefficients = coefficients, thresholds = cutoffs, predictions = predictions)
}

export_results <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) stop("Cannot create output.")
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
