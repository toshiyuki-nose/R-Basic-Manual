# One row represents one completed order in a single category and region.
read_sales <- function(path) {
  if (!file.exists(path)) stop("Input file not found: ", path)
  fields <- c("order_id", "order_date", "category", "region", "sales_jpy")
  widths <- count.fields(path, sep = ",", quote = '"', comment.char = "")
  if (length(widths) < 2) stop("Expected at least one order.")
  if (anyNA(widths) || any(widths != length(fields))) stop("Expected five fields per row.")
  x <- read.csv(path, colClasses = "character", check.names = FALSE,
                fill = FALSE, fileEncoding = "UTF-8")
  if (anyDuplicated(names(x)) || !setequal(names(x), fields)) stop("Invalid header.")
  x[] <- lapply(x, trimws)
  if (anyNA(x) || any(x == "") || any(x == "NA")) stop("Missing order data.")
  if (anyDuplicated(x$order_id)) stop("Duplicate order ID.")
  dates <- as.Date(x$order_date, format = "%Y-%m-%d")
  if (anyNA(dates) || any(format(dates, "%Y-%m-%d") != x$order_date)) {
    stop("Invalid order date. Use YYYY-MM-DD.")
  }
  if (any(!grepl("^[0-9]+$", x$sales_jpy))) stop("Expected non-negative whole yen.")
  x$sales_jpy <- as.numeric(x$sales_jpy)
  if (sum(x$sales_jpy) > 2^53 - 1) stop("Total exceeds the exact integer range.")
  x$month <- format(dates, "%Y-%m")
  x
}

kpis <- function(sales) {
  data.frame(sales_jpy = sum(sales), orders = length(sales),
             aov_jpy = round(mean(sales), 2))
}

group_kpis <- function(x, field) {
  groups <- split(x$sales_jpy, x[[field]])
  out <- data.frame(group = names(groups), do.call(rbind, lapply(groups, kpis)),
                    row.names = NULL)
  names(out)[1] <- field
  out
}

# Compare only consecutive calendar months with a positive baseline.
growth_pct <- function(values, adjacent) {
  previous <- c(NA_real_, head(values, -1))
  valid <- adjacent & !is.na(previous) & previous > 0
  change <- rep(NA_real_, length(values))
  change[valid] <- round(100 * (values[valid] / previous[valid] - 1), 2)
  change
}

analyze_sales <- function(path = "data/sample.csv") {
  x <- read_sales(path)
  overall <- kpis(x$sales_jpy)
  monthly <- group_kpis(x, "month")
  monthly <- monthly[order(monthly$month), ]
  index <- as.integer(substr(monthly$month, 1, 4)) * 12 +
           as.integer(substr(monthly$month, 6, 7))
  adjacent <- c(FALSE, diff(index) == 1)
  monthly$sales_mom_pct <- growth_pct(monthly$sales_jpy, adjacent)
  monthly$orders_mom_pct <- growth_pct(monthly$orders, adjacent)
  monthly$aov_mom_pct <- growth_pct(monthly$sales_jpy / monthly$orders, adjacent)

  breakdown <- function(field) {
    out <- group_kpis(x, field)
    out$share_pct <- if (overall$sales_jpy > 0) {
      round(100 * out$sales_jpy / overall$sales_jpy, 2)
    } else NA_real_
    out[order(-out$sales_jpy, out[[field]]), ]
  }
  list(summary = overall, monthly = monthly,
       category = breakdown("category"), region = breakdown("region"))
}

export_kpis <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) {
    stop("Cannot create output directory: ", folder)
  }
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
