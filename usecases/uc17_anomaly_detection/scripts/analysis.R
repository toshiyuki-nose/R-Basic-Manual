read_sample <- function(path) {
  if (!file.exists(path)) stop("Missing input: ", path)
  fields <- c("date", "orders")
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

analyze <- function(path = "data/sample.csv", threshold = 3.5) {
  stopifnot(is.numeric(threshold), length(threshold) == 1, is.finite(threshold), threshold > 0)
  x <- read_sample(path)
  if (nrow(x) <= 28) stop("Need more than 28 days.")
  # The current day never contributes to its own baseline.
  scores <- do.call(rbind, lapply(29:nrow(x), function(i) {
    past <- x$orders[(i-28):(i-1)]
    center <- median(past)
    spread <- mad(past, center = center, constant = 1.4826)
    delta <- x$orders[i] - center
    z <- if (spread > 0) delta / spread else NA_real_
    alert <- if (spread > 0) abs(z) > threshold else delta != 0
    data.frame(date = x$date[i], orders = x$orders[i], center, spread, z,
               flag = if (!alert) "Normal" else if (delta > 0) "Spike" else "Drop")
  }))
  alerts <- subset(scores, flag != "Normal")
  result <- data.frame(scored = nrow(scores), threshold, alerts = nrow(alerts),
                       spikes = sum(scores$flag == "Spike"), drops = sum(scores$flag == "Drop"))
  list(summary = result, scores = scores, alerts = alerts)
}

export_results <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) stop("Cannot create output.")
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
