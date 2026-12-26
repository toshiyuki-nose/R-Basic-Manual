read_sample <- function(path) {
  if (!file.exists(path)) stop("Missing input: ", path)
  fields <- c("store_id", "visitors", "orders")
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
  for (key in c("visitors", "orders")) {
    if (any(!grepl("^[0-9]+$", x[[key]]))) stop("Invalid number: ", key)
    x[[key]] <- as.numeric(x[[key]])
    if (any(!is.finite(x[[key]]) | x[[key]] > 1e9)) stop("Number out of range.")
  }
  x
}

analyze <- function(path = "data/sample.csv") {
  x <- read_sample(path)
  if (nrow(x) < 5) stop("Need at least five stores.")
  estimate <- function(d) {
    if (sd(d$visitors) == 0 || sd(d$orders) == 0) {
      return(data.frame(pearson = NA_real_, spearman = NA_real_))
    }
    data.frame(pearson = cor(d$visitors, d$orders),
               spearman = cor(d$visitors, d$orders, method = "spearman"))
  }
  full <- estimate(x)
  if (is.na(full$pearson)) stop("Both variables must vary.")
  # Keep every store in the primary result. Omit one at a time for sensitivity.
  sensitivity <- do.call(rbind, lapply(seq_len(nrow(x)), function(i) {
    data.frame(omitted = x$store_id[i], estimate(x[-i, ]))
  }))
  sensitivity$change <- sensitivity$pearson - full$pearson
  sensitivity <- sensitivity[order(-abs(sensitivity$change), sensitivity$omitted), ]
  rownames(sensitivity) <- NULL
  result <- data.frame(stores = nrow(x), full, most_influential = sensitivity$omitted[1],
                       pearson_without = sensitivity$pearson[1])
  list(summary = result, sensitivity = sensitivity)
}

export_results <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) stop("Cannot create output.")
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
