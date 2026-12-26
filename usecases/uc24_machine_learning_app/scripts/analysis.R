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

fit_model <- function(x) {
  if (!all(x$split %in% c("train","test")) || !all(x$purchased %in% 0:1)) {
    stop("Invalid split or outcome.")
  }
  train <- subset(x, split == "train")
  if (nrow(train) < 20 || length(unique(train$purchased)) != 2 || !any(x$split == "test")) {
    stop("Need both classes in training and a separate test set.")
  }
  fit <- glm(purchased ~ visits + cart_items + days_since_visit,
             data = train, family = binomial())
  if (!fit$converged || fit$boundary || anyNA(coef(fit))) stop("Unstable model.")
  fit
}

score_case <- function(fit, visits, cart, days, threshold) {
  v <- c(visits, cart, days)
  if (length(v) != 3 || !is.numeric(v) || any(!is.finite(v)) ||
      any(v < 0 | v != floor(v) | v > c(15,10,30)) ||
      length(threshold) != 1 || !is.numeric(threshold) || !is.finite(threshold) ||
      threshold < 0 || threshold > 1) stop("Invalid scenario.")
  inputs <- data.frame(visits, cart_items=cart, days_since_visit=days)
  prob <- unname(predict(fit, newdata=inputs, type="response"))
  data.frame(inputs, probability=prob, threshold, flagged=prob >= threshold)
}

evaluate <- function(fit, x, threshold) {
  test <- subset(x, split == "test")
  prob <- predict(fit, newdata=test, type="response")
  flag <- prob >= threshold
  buyers <- test$purchased == 1
  data.frame(threshold, customers=nrow(test), flagged=sum(flag), hits=sum(flag & buyers),
             false_alarms=sum(flag & !buyers), missed=sum(!flag & buyers),
             brier=mean((prob-test$purchased)^2))
}

analyze <- function(path = "data/sample.csv") {
  x <- read_sample(path)
  fit <- fit_model(x)
  summary <- do.call(rbind,lapply(c(0.3,0.5,0.7),function(t) evaluate(fit,x,t)))
  scenarios <- do.call(rbind,lapply(0:6,function(n) score_case(fit,5,n,7,0.5)))
  list(summary=summary, scenarios=scenarios)
}

export_results <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) stop("Cannot create output.")
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
