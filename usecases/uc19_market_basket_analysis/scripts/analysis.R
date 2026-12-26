read_sample <- function(path) {
  if (!file.exists(path)) stop("Missing input: ", path)
  fields <- c("basket_id", "item")
  widths <- count.fields(path, sep = ",", quote = '"', comment.char = "")
  if (length(widths) < 2 || anyNA(widths) || any(widths != length(fields))) {
    stop("Empty or malformed input.")
  }
  x <- read.csv(path, colClasses = "character", check.names = FALSE,
                fileEncoding = "UTF-8", fill = FALSE)
  if (anyDuplicated(names(x)) || !setequal(names(x), fields)) stop("Invalid header.")
  x[] <- lapply(x, trimws)
  if (anyNA(x) || any(x == "") || any(x == "NA")) stop("Missing value.")
  if (anyDuplicated(x[c("basket_id","item")])) stop("Duplicate record.")
  x
}

analyze <- function(path = "data/sample.csv", min_support = 0.15, min_confidence = 0.5) {
  stopifnot(length(min_support) == 1, length(min_confidence) == 1,
            is.numeric(min_support), is.numeric(min_confidence),
            min_support > 0, min_support <= 1, min_confidence >= 0, min_confidence <= 1)
  x <- read_sample(path)
  baskets <- table(x$basket_id, x$item)
  if (ncol(baskets) < 2) stop("Need two distinct items.")
  counts <- crossprod(baskets)
  n <- nrow(baskets)
  pairs <- which(row(counts) != col(counts), arr.ind = TRUE)
  lhs <- pairs[,1]
  rhs <- pairs[,2]
  both <- counts[pairs]
  rules <- data.frame(from = colnames(counts)[lhs], to = colnames(counts)[rhs],
                      together = both, support = both / n,
                      confidence = both / diag(counts)[lhs],
                      lift = both * n / (diag(counts)[lhs] * diag(counts)[rhs]))
  rules <- rules[rules$support >= min_support & rules$confidence >= min_confidence, ]
  rules <- rules[order(-rules$lift, -rules$confidence, rules$from, rules$to), ]
  rownames(rules) <- NULL
  summary <- data.frame(baskets = n, items = ncol(baskets), min_support, min_confidence,
                        rules = nrow(rules), above_one = sum(rules$lift > 1))
  list(summary = summary, rules = rules)
}

export_results <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) stop("Cannot create output.")
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
