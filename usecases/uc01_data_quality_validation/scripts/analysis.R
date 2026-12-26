# Read as text so invalid values remain visible in the findings.
fields <- c("order_id", "order_date", "ship_date", "quantity", "unit_price", "amount")

read_orders <- function(path) {
  if (!file.exists(path)) stop("Input file not found: ", path)
  widths <- count.fields(path, sep = ",", quote = '"', comment.char = "")
  if (length(widths) < 2) stop("Expected a header and at least one order.")
  if (anyNA(widths) || any(widths != length(fields))) {
    stop("Expected six fields per record.")
  }
  orders <- read.csv(path, colClasses = "character", check.names = FALSE,
                     na.strings = NULL, fill = FALSE, fileEncoding = "UTF-8")
  if (!setequal(names(orders), fields) || anyDuplicated(names(orders))) {
    stop("Expected columns: ", paste(fields, collapse = ", "))
  }
  orders <- orders[fields]
  orders[] <- lapply(orders, function(x) {
    x <- trimws(x)
    x[x %in% c("", "NA")] <- NA_character_
    x
  })
  orders
}

validate_orders <- function(path = "data/sample.csv", review_limit = 100) {
  x <- read_orders(path)
  stopifnot(length(review_limit) == 1, is.numeric(review_limit),
            is.finite(review_limit), review_limit >= 0)
  findings <- list()

  # Keep every violation, including multiple findings for the same record.
  flag <- function(mask, field, rule, reason, severity = "ERROR") {
    rows <- which(mask)
    findings[[length(findings) + 1L]] <<- data.frame(
      record = rows, order_id = x$order_id[rows], field = rep(field, length(rows)),
      value = x[[field]][rows], rule = rep(rule, length(rows)),
      severity = rep(severity, length(rows)), reason = rep(reason, length(rows))
    )
  }

  for (field in fields) {
    flag(is.na(x[[field]]), field, "required", "Supply a value.")
  }
  ids <- x$order_id
  repeated <- duplicated(ids) | duplicated(ids, fromLast = TRUE)
  flag(!is.na(ids) & repeated, "order_id", "duplicate", "Review all rows with this ID.")

  parse_date <- function(field) {
    raw <- x[[field]]
    date <- as.Date(raw, format = "%Y-%m-%d")
    bad <- !is.na(raw) & (is.na(date) | format(date, "%Y-%m-%d") != raw)
    flag(bad, field, "date", "Use a real calendar date in YYYY-MM-DD format.")
    date[bad] <- NA
    date
  }
  ordered <- parse_date("order_date")
  shipped <- parse_date("ship_date")
  flag(shipped < ordered, "ship_date", "chronology", "Shipment precedes the order.")

  parse_number <- function(field, minimum, maximum) {
    raw <- x[[field]]
    bad <- !is.na(raw) & !grepl("^-?[0-9]+$", raw)
    flag(bad, field, "integer", "Use whole numbers without separators.")
    raw[bad] <- NA_character_
    number <- as.numeric(raw)
    outside <- number < minimum | number > maximum
    flag(outside, field, "range", sprintf("Expected %.0f to %.0f.", minimum, maximum))
    number[which(outside)] <- NA
    number
  }

  # Bound the operands so integer yen totals stay exact in R doubles.
  qty <- parse_number("quantity", 1, 1e6)
  price <- parse_number("unit_price", 0, 1e9)
  amount <- parse_number("amount", 0, 1e15)
  flag(amount != qty * price, "amount", "total", "Expected quantity times unit price.")
  flag(qty > review_limit, "quantity", "high_volume",
       paste("Check quantities above", review_limit), "WARNING")

  issues <- do.call(rbind, findings)
  issues <- issues[order(issues$record, issues$field), ]
  status <- rep("PASS", nrow(x))
  status[issues$record[issues$severity == "WARNING"]] <- "REVIEW"
  status[issues$record[issues$severity == "ERROR"]] <- "FAIL"
  records <- data.frame(record = seq_len(nrow(x)), order_id = ids, status = status)
  summary <- data.frame(records = nrow(x), passed = sum(status == "PASS"),
                        review = sum(status == "REVIEW"), failed = sum(status == "FAIL"),
                        errors = sum(issues$severity == "ERROR"),
                        warnings = sum(issues$severity == "WARNING"))
  list(summary = summary, records = records, issues = issues)
}

export_results <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) {
    stop("Cannot create output directory: ", folder)
  }
  for (name in names(results)) {
    write.csv(results[[name]], file.path(folder, paste0(name, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
