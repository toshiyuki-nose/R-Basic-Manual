read_sample <- function(path) {
  if (!file.exists(path)) stop("Missing input: ", path)
  fields <- c("customer_id", "recency_days", "frequency", "monetary_jpy", "segment")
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
  for (key in c("recency_days", "frequency", "monetary_jpy")) {
    if (any(!grepl("^[0-9]+$", x[[key]]))) stop("Invalid number: ", key)
    x[[key]] <- as.numeric(x[[key]])
    if (any(!is.finite(x[[key]]) | x[[key]] > 1e9)) stop("Number out of range.")
  }
  x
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

analyze <- function(path = "data/sample.csv") {
  x <- read_sample(path)
  if (any(x$frequency < 1 | x$monetary_jpy < 1)) stop("Expected positive orders and spend.")
  x <- x[order(x$customer_id), ]
  features <- x[c("recency_days", "frequency", "monetary_jpy")]
  if (nrow(unique(features)) < 6 || any(vapply(features, sd, numeric(1)) == 0)) {
    stop("Need six distinct profiles with variation in every feature.")
  }
  # Standardize the three measurements. The UC04 segment is excluded.
  z <- scale(features)
  fits <- with_seed(13, lapply(2:5, function(k) kmeans(z, k, nstart = 50, iter.max = 100)))
  diagnostics <- data.frame(k = 2:5,
    within_ss = vapply(fits, function(f) f$tot.withinss, numeric(1)),
    explained_pct = vapply(fits, function(f) 100 * f$betweenss / f$totss, numeric(1)))
  fit <- fits[[2]]  # Use three groups for a compact teaching example.
  x$cluster <- paste0("K", match(fit$cluster, order(fit$centers[, "recency_days"])))
  centers <- aggregate(features, list(cluster = x$cluster), mean)
  centers$customers <- as.integer(table(x$cluster))
  cross <- as.data.frame.matrix(table(x$segment, x$cluster))
  comparison <- data.frame(segment = rownames(cross), cross, row.names = NULL)
  list(summary = centers, assignments = x, comparison = comparison, diagnostics = diagnostics)
}

export_results <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) stop("Cannot create output.")
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
