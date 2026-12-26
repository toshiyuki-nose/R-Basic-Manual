read_sample <- function(path) {
  if (!file.exists(path)) stop("Missing input: ", path)
  fields <- c("customer_id", "split", "inactive_days", "tickets", "tenure_months", "sessions", "churned")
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
  for (key in c("inactive_days", "tickets", "tenure_months", "sessions", "churned")) {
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

# Limit the seed change to this call, including when the fit fails.
with_seed <- function(seed, code) {
  saved <- exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
  if (saved) old <- get(".Random.seed", envir = .GlobalEnv)
  on.exit({
    if (saved) assign(".Random.seed", old, envir = .GlobalEnv)
    else rm(".Random.seed", envir = .GlobalEnv)
  })
  set.seed(seed)
  force(code)
}

# Grow a binary classification tree. Each leaf stores its positive fraction.
grow <- function(x, y, mtry, depth = 0L, min_leaf = 8L) {
  n <- length(y)
  leaf <- list(prob = mean(y))
  if (depth >= 6 || n < 2 * min_leaf || length(unique(y)) == 1) return(leaf)
  best <- 0
  candidates <- if (mtry == ncol(x)) seq_len(ncol(x)) else sample.int(ncol(x), mtry)
  for (j in candidates) {
    ord <- order(x[, j])
    sorted <- x[ord, j]
    cuts <- which(diff(sorted) > 0)
    cuts <- cuts[cuts >= min_leaf & n - cuts >= min_leaf]
    if (!length(cuts)) next
    left <- cumsum(y[ord])[cuts]
    right <- sum(y) - left
    # Reduction in weighted Gini impurity, up to a constant factor.
    gain <- left^2 / cuts + right^2 / (n - cuts) - sum(y)^2 / n
    i <- which.max(gain)
    if (gain[i] > best + 1e-12) {
      best <- gain[i]
      feature <- j
      boundary <- mean(sorted[cuts[i] + 0:1])
    }
  }
  if (best == 0) return(leaf)
  low <- x[, feature] <= boundary
  list(feature = feature, boundary = boundary,
       left = grow(x[low, , drop = FALSE], y[low], mtry, depth + 1L, min_leaf),
       right = grow(x[!low, , drop = FALSE], y[!low], mtry, depth + 1L, min_leaf))
}

predict_tree <- function(node, x) {
  if (!nrow(x)) return(numeric())
  if (!is.null(node$prob)) return(rep(node$prob, nrow(x)))
  low <- x[, node$feature] <= node$boundary
  result <- numeric(nrow(x))
  result[low] <- predict_tree(node$left, x[low, , drop = FALSE])
  result[!low] <- predict_tree(node$right, x[!low, , drop = FALSE])
  result
}

analyze <- function(path = "data/sample.csv") {
  x <- read_sample(path)
  if (!all(x$split %in% c("train", "test"))) stop("Invalid split.")
  if (!all(x$churned %in% 0:1)) stop("Expected binary outcomes.")
  x <- x[order(x$customer_id), ]
  train <- subset(x, split == "train")
  test <- subset(x, split == "test")
  if (!nrow(test) || nrow(train) < 20 || length(unique(train$churned)) < 2) {
    stop("Need two training classes, 20 training rows and a test set.")
  }
  baseline <- rep(mean(train$churned), nrow(test))
  features <- c("inactive_days", "tickets", "tenure_months", "sessions")
  design <- as.matrix(train[features])
  heldout <- as.matrix(test[features])
  single <- grow(design, train$churned, length(features))
  tree_prob <- predict_tree(single, heldout)
  # Bootstrap rows once per tree, then resample two features at each split.
  n <- nrow(train)
  scores <- with_seed(15, replicate(101, {
    rows <- sample.int(n, n, replace = TRUE)
    model <- grow(design[rows, , drop = FALSE], train$churned[rows], 2)
    predict_tree(model, heldout)
  }))
  forest_prob <- rowMeans(matrix(scores, nrow = nrow(test)))
  actual <- test$churned
  results <- rbind(evaluate(actual, baseline, "baseline"),
                   evaluate(actual, tree_prob, "tree"),
                   evaluate(actual, forest_prob, "forest"))
  predictions <- data.frame(customer_id = test$customer_id, actual, baseline,
                            tree = tree_prob, forest = forest_prob,
                            predicted = as.integer(forest_prob >= 0.5))
  list(summary = results, predictions = predictions)
}

export_results <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) stop("Cannot create output.")
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
