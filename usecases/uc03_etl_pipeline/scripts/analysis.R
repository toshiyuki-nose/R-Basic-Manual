# Extract two independent feeds and map each to the same columns.
extract_orders <- function(folder) {
  csv <- file.path(folder, "web.csv")
  book <- file.path(folder, "store.xlsx")
  for (path in c(csv, book)) {
    if (!file.exists(path)) stop("Missing source: ", path)
  }
  widths <- count.fields(csv, sep = ",", quote = '"', comment.char = "")
  if (anyNA(widths) || any(widths != 5)) stop("Expected five CSV fields per record.")
  web <- read.csv(csv, colClasses = "character", check.names = FALSE,
                  fileEncoding = "UTF-8", fill = FALSE)
  store <- readxl::read_excel(book, sheet = "Orders", col_types = "text",
                              .name_repair = "minimal")
  fields <- c("order_id", "order_date", "region", "quantity", "unit_price")
  align <- function(x, headers, source) {
    if (anyDuplicated(names(x)) || !setequal(names(x), headers)) {
      stop("Invalid column names in ", source)
    }
    if (!nrow(x)) stop("Empty source: ", source)
    x <- as.data.frame(x[headers])
    names(x) <- fields
    x[] <- lapply(x, trimws)
    x$source <- source
    x$record <- seq_len(nrow(x))
    x
  }
  rbind(align(web, fields, "web"),
        align(store, c("ID", "Date", "Area", "Units", "Price"), "store"))
}

# Keep invalid rows for review. Never pick a winner for duplicate keys.
transform_orders <- function(raw) {
  x <- raw
  x$order_id <- toupper(x$order_id)
  x$region <- tolower(x$region)
  dates <- gsub("/", "-", x$order_date, fixed = TRUE)
  parsed <- as.Date(dates, format = "%Y-%m-%d")
  id <- x$order_id
  duplicate <- duplicated(id) | duplicated(id, fromLast = TRUE)
  valid_id <- !is.na(id) & grepl("^[A-Z0-9]+$", id)
  valid_number <- function(value, min_value) {
    digits <- !is.na(value) & grepl("^[0-9]{1,7}$", value)
    digits[digits] <- as.numeric(value[digits]) >= min_value
    digits
  }
  checks <- data.frame(
    invalid_id = !valid_id,
    duplicate_id = valid_id & duplicate,
    invalid_date = is.na(parsed) | format(parsed, "%Y-%m-%d") != dates,
    invalid_region = !x$region %in% c("east", "west", "central"),
    invalid_quantity = !valid_number(x$quantity, 1),
    invalid_price = !valid_number(x$unit_price, 0)
  )
  reason <- apply(checks, 1, function(row) paste(names(row)[row], collapse = "|"))
  ok <- reason == ""
  rejected <- raw[!ok, ]
  rejected$reason <- reason[!ok]

  orders <- x[ok, ]
  orders$order_date <- dates[ok]
  orders$region <- tools::toTitleCase(orders$region)
  orders$quantity <- as.integer(orders$quantity)
  orders$unit_price <- as.integer(orders$unit_price)
  orders$sales_jpy <- as.numeric(orders$quantity) * orders$unit_price
  if (sum(orders$sales_jpy) > 2^53 - 1) stop("Sales exceed exact integer precision.")
  list(orders = orders, rejected = rejected)
}

# A transaction covers both tables, the audit entry and the read-back checks.
load_snapshot <- function(batch, database) {
  con <- DBI::dbConnect(RSQLite::SQLite(), database)
  on.exit(DBI::dbDisconnect(con), add = TRUE)
  DBI::dbWithTransaction(con, {
    DBI::dbExecute(con, "CREATE TABLE IF NOT EXISTS orders (
      order_id TEXT PRIMARY KEY NOT NULL, order_date TEXT NOT NULL, region TEXT NOT NULL,
      quantity INTEGER NOT NULL CHECK(quantity > 0), unit_price INTEGER NOT NULL,
      source TEXT NOT NULL, record INTEGER NOT NULL, sales_jpy REAL NOT NULL)")
    DBI::dbExecute(con, "CREATE TABLE IF NOT EXISTS rejected (
      order_id TEXT, order_date TEXT, region TEXT, quantity TEXT, unit_price TEXT,
      source TEXT NOT NULL, record INTEGER NOT NULL, reason TEXT NOT NULL)")
    DBI::dbExecute(con, "CREATE TABLE IF NOT EXISTS run_log (
      run_id INTEGER PRIMARY KEY, loaded_utc TEXT, extracted INTEGER,
      accepted INTEGER, rejected INTEGER, sales_jpy REAL)")
    DBI::dbExecute(con, "DELETE FROM orders")
    DBI::dbExecute(con, "DELETE FROM rejected")
    for (table in c("orders", "rejected")) {
      expected <- batch[[table]]
      if (nrow(expected)) DBI::dbAppendTable(con, table, expected)
      actual <- DBI::dbGetQuery(con, paste("SELECT * FROM", table, "ORDER BY rowid"))
      if (!isTRUE(all.equal(expected, actual, check.attributes = FALSE, tolerance = 0))) {
        stop("Read-back mismatch in ", table)
      }
    }
    DBI::dbExecute(con, "INSERT INTO run_log
      (loaded_utc, extracted, accepted, rejected, sales_jpy)
      VALUES (datetime('now'), ?, ?, ?, ?)",
      params = list(batch$summary$extracted, nrow(batch$orders),
                    nrow(batch$rejected), sum(batch$orders$sales_jpy)))
    audit <- DBI::dbGetQuery(con, "SELECT * FROM run_log ORDER BY run_id DESC LIMIT 1")
    totals <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n, SUM(sales_jpy) AS sales FROM orders")
    stopifnot(audit$extracted == totals$n + nrow(batch$rejected),
              audit$accepted == totals$n, audit$sales_jpy == totals$sales)
    audit
  })
}

run_pipeline <- function(input = "data", output = "output") {
  raw <- extract_orders(input)
  batch <- transform_orders(raw)
  if (!nrow(batch$orders)) stop("No valid orders. Previous snapshot preserved.")
  batch$summary <- data.frame(extracted = nrow(raw))
  if (!dir.exists(output) && !dir.create(output, recursive = TRUE)) stop("Cannot create output.")
  batch$summary <- load_snapshot(batch, file.path(output, "warehouse.sqlite"))
  for (name in names(batch)) {
    write.csv(batch[[name]], file.path(output, paste0(name, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
  batch
}
