# The window includes the reference day and the preceding 179 days.
reference_day <- as.Date("2025-06-30")
window_days <- 180L

read_orders <- function(path) {
  if (!file.exists(path)) stop("Missing input: ", path)
  fields <- c("order_id", "customer_id", "order_date", "sales_jpy")
  widths <- count.fields(path, sep = ",", quote = '"', comment.char = "")
  if (length(widths) < 2) stop("Expected at least one order.")
  if (anyNA(widths) || any(widths != 4)) stop("Expected four fields per row.")
  x <- read.csv(path, colClasses = "character", check.names = FALSE,
                fileEncoding = "UTF-8", fill = FALSE)
  if (anyDuplicated(names(x)) || !setequal(names(x), fields)) stop("Invalid header.")
  x[] <- lapply(x, trimws)
  if (anyNA(x) || any(x == "") || any(x == "NA")) stop("Missing order data.")
  if (anyDuplicated(x$order_id)) stop("Duplicate order ID.")
  dates <- as.Date(x$order_date, format = "%Y-%m-%d")
  if (anyNA(dates) || any(format(dates, "%Y-%m-%d") != x$order_date)) {
    stop("Invalid order date.")
  }
  x$order_date <- dates
  if (any(!grepl("^[0-9]+$", x$sales_jpy))) stop("Expected whole yen.")
  x$sales_jpy <- as.numeric(x$sales_jpy)
  if (any(x$sales_jpy <= 0) || sum(x$sales_jpy) > 2^53 - 1) {
    stop("Expected positive amounts within the exact integer range.")
  }
  x
}

# Fixed bands make tied values and boundary decisions easy to explain.
score_rfm <- function(days, orders, yen) {
  r <- 3L - (days > 30) - (days > 90)
  f <- 1L + (orders >= 2) + (orders >= 4)
  m <- 1L + (yen >= 10000) + (yen >= 30000)
  segment <- rep("Inactive", length(r))
  segment[r == 1 & (f == 3 | m == 3)] <- "At risk"
  segment[r == 2] <- "Cooling"
  segment[r == 3 & f == 1] <- "Recent single"
  segment[r == 3 & f >= 2] <- "Active repeat"
  segment[r == 3 & f == 3 & m == 3] <- "Champions"
  data.frame(r, f, m, rfm = paste0(r, f, m), segment)
}

analyze_rfm <- function(path = "data/sample.csv", as_of = reference_day) {
  stopifnot(inherits(as_of, "Date"), length(as_of) == 1, is.finite(as_of))
  input <- read_orders(path)
  start <- as_of - (window_days - 1L)
  x <- input[input$order_date >= start & input$order_date <= as_of, ]
  if (!nrow(x)) stop("No purchases in the analysis window.")

  customers <- do.call(rbind, lapply(split(x, x$customer_id), function(group) {
    last <- max(group$order_date)
    data.frame(customer_id = group$customer_id[1], last_order = last,
               recency_days = as.integer(as_of - last), frequency = nrow(group),
               monetary_jpy = sum(group$sales_jpy))
  }))
  rownames(customers) <- NULL
  scores <- with(customers, score_rfm(recency_days, frequency, monetary_jpy))
  customers <- cbind(customers, scores)
  segments <- do.call(rbind, lapply(split(customers, customers$segment), function(g) {
    data.frame(segment = g$segment[1], customers = nrow(g), orders = sum(g$frequency),
               sales_jpy = sum(g$monetary_jpy))
  }))
  segments$customer_pct <- round(100 * segments$customers / nrow(customers), 2)
  segments$sales_pct <- round(100 * segments$sales_jpy / sum(x$sales_jpy), 2)
  segments <- segments[order(-segments$sales_jpy, segments$segment), ]
  rownames(segments) <- NULL
  summary <- data.frame(start_date = start, as_of = as_of, customers = nrow(customers),
                        orders = nrow(x), excluded_orders = nrow(input) - nrow(x),
                        sales_jpy = sum(x$sales_jpy))
  stopifnot(sum(segments$customers) == summary$customers,
            sum(segments$orders) == summary$orders,
            sum(segments$sales_jpy) == summary$sales_jpy)
  list(summary = summary, customers = customers, segments = segments)
}

export_rfm <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) {
    stop("Cannot create output directory: ", folder)
  }
  for (name in names(results)) {
    write.csv(results[[name]], file.path(folder, paste0(name, ".csv")),
              fileEncoding = "UTF-8", row.names = FALSE)
  }
}
