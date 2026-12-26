read_sample <- function(path) {
  if (!file.exists(path)) stop("Missing input: ", path)
  fields <- c("variant", "users", "conversions")
  widths <- count.fields(path, sep = ",", quote = '"', comment.char = "")
  if (length(widths) < 2 || anyNA(widths) || any(widths != length(fields))) {
    stop("Empty or malformed input.")
  }
  x <- read.csv(path, colClasses = "character", check.names = FALSE,
                fileEncoding = "UTF-8", fill = FALSE)
  if (anyDuplicated(names(x)) || !setequal(names(x), fields)) stop("Invalid header.")
  x[] <- lapply(x, trimws)
  if (anyNA(x) || any(x == "") || any(x == "NA")) stop("Missing value.")
  if (anyDuplicated(x$variant)) stop("Duplicate ID.")
  for (key in c("users", "conversions")) {
    if (any(!grepl("^[0-9]+$", x[[key]]))) stop("Invalid number: ", key)
    x[[key]] <- as.numeric(x[[key]])
    if (any(!is.finite(x[[key]]) | x[[key]] > 1e9)) stop("Number out of range.")
  }
  x
}

# Fixed-horizon comparison of two independent binomial proportions.
analyze <- function(path = "data/sample.csv") {
  x <- read_sample(path)
  if (!setequal(x$variant, c("A", "B"))) stop("Expected variants A and B.")
  x <- x[match(c("A", "B"), x$variant), ]
  if (any(x$users == 0 | x$conversions > x$users)) stop("Invalid conversion counts.")
  x$nonconversions <- x$users - x$conversions
  if (any(x$conversions < 10 | x$nonconversions < 10)) {
    stop("Sparse counts. This normal approximation requires at least 10 of each outcome per arm.")
  }
  x$rate_pct <- 100 * x$conversions / x$users
  # Put B first so the estimate and confidence interval both use B minus A.
  fit <- prop.test(rev(x$conversions), rev(x$users), alternative = "two.sided",
                   conf.level = 0.95, correct = FALSE)
  delta <- x$rate_pct[2] - x$rate_pct[1]
  result <- data.frame(difference_pp = delta, relative_lift_pct = 100 * delta / x$rate_pct[1],
                       lower_pp = 100 * fit$conf.int[1], upper_pp = 100 * fit$conf.int[2],
                       p_value = fit$p.value, alpha = 0.05,
                       decision = if (fit$p.value < 0.05) "Reject H0" else "Do not reject H0")
  list(summary = result, variants = x)
}

export_results <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) stop("Cannot create output.")
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
