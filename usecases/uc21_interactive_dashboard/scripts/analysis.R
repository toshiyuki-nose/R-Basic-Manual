read_sample <- function(path) {
  if (!file.exists(path)) stop("Missing input: ", path)
  fields <- c("order_id", "date", "region", "category", "sales_jpy")
  widths <- count.fields(path, sep = ",", quote = '"', comment.char = "")
  if (length(widths) < 2 || anyNA(widths) || any(widths != length(fields))) {
    stop("Empty or malformed input.")
  }
  x <- read.csv(path, colClasses = "character", check.names = FALSE,
                fileEncoding = "UTF-8", fill = FALSE)
  if (anyDuplicated(names(x)) || !setequal(names(x), fields)) stop("Invalid header.")
  x[] <- lapply(x, trimws)
  if (anyNA(x) || any(x == "") || any(x == "NA")) stop("Missing value.")
  if (anyDuplicated(x$order_id)) stop("Duplicate ID.")
  if (!all(x$region %in% c("East","West","Central")) ||
      !all(x$category %in% c("Books","Home","Tech"))) stop("Unknown region or category.")
  dates <- as.Date(x$date, format = "%Y-%m-%d")
  if (anyNA(dates) || any(format(dates, "%Y-%m-%d") != x$date)) stop("Invalid date.")
  if (!all(grepl("^[0-9]{1,9}$", x$sales_jpy))) stop("Invalid sales.")
  x$sales_jpy <- as.numeric(x$sales_jpy)
  x$month <- format(dates, "%Y-%m")
  x
}

sales_view <- function(x, region = "All", category = "All") {
  if (region != "All") x <- x[x$region == region, ]
  if (category != "All") x <- x[x$category == category, ]
  if (!nrow(x)) stop("No matching orders.")
  kpi <- data.frame(region, category, orders = nrow(x), sales_jpy = sum(x$sales_jpy),
                    aov_jpy = mean(x$sales_jpy))
  monthly <- aggregate(sales_jpy ~ month, x, sum)
  list(summary = kpi, monthly = monthly, orders = x)
}

analyze <- function(path = "data/sample.csv") sales_view(read_sample(path))

export_results <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) stop("Cannot create output.")
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
