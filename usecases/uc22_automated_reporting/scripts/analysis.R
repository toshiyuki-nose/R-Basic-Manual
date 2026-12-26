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
# Render in a temporary folder first. Publish only after all regions render.
render_batch <- function(x, folder = "output") {
  regions <- c("All", sort(unique(x$region)))
  stage <- tempfile("batch-")
  stopifnot(dir.create(stage))
  manifest <- do.call(rbind, lapply(regions, function(region) {
    filename <- if (region == "All") "report.html" else paste0("report_", region, ".html")
    view <- sales_view(x, region)
    rmarkdown::render("report.Rmd", params = list(region = region, orders = x),
                      output_file = filename, output_dir = stage, quiet = TRUE,
                      envir = new.env())
    data.frame(file = filename, view$summary)
  }))
  stopifnot(sum(manifest$sales_jpy[-1]) == manifest$sales_jpy[1],
            sum(manifest$orders[-1]) == manifest$orders[1])
  if (!dir.exists(folder)) stopifnot(dir.create(folder, recursive = TRUE))
  stopifnot(file.copy(file.path(stage, manifest$file), folder, overwrite = TRUE))
  write.csv(manifest, file.path(folder, "manifest.csv"), row.names = FALSE)
  manifest
}
