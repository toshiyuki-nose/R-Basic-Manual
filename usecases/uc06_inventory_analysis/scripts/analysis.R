# Read the two feeds as text before converting counts and dates.
read_feed <- function(path, fields, numeric_fields) {
  if (!file.exists(path)) stop("Missing file: ", path)
  widths <- count.fields(path, sep = ",", quote = '"', comment.char = "")
  if (length(widths) < 2 || anyNA(widths) || any(widths != length(fields))) {
    stop("Empty or malformed input: ", path)
  }
  x <- read.csv(path, colClasses = "character", check.names = FALSE,
                fileEncoding = "UTF-8", fill = FALSE)
  if (anyDuplicated(names(x)) || !setequal(names(x), fields)) stop("Invalid header.")
  x[] <- lapply(x, trimws)
  if (anyNA(x) || any(x == "") || any(x == "NA")) stop("Missing value.")
  for (field in numeric_fields) {
    if (any(!grepl("^[0-9]{1,7}$", x[[field]]))) stop("Invalid whole number: ", field)
    x[[field]] <- as.numeric(x[[field]])
  }
  x
}

# Sales approximate demand. Lead time is fixed, with no open orders or backorders.
stock_metrics <- function(product, movements, z) {
  m <- movements[order(movements$date), ]
  closing <- product$opening_units + cumsum(m$received - m$sold)
  if (any(closing < 0)) stop("Negative stock: ", product$product_id)
  opening <- c(product$opening_units, head(closing, -1))
  average <- mean((opening + closing) / 2)
  on_hand <- tail(closing, 1)
  sold <- sum(m$sold)
  daily <- mean(m$sold)
  safety <- ceiling(z * sd(m$sold) * sqrt(product$lead_days))
  point <- ceiling(sold * product$lead_days / nrow(m)) + safety
  status <- if (sold == 0) {
    if (on_hand > 0) "Idle" else "No activity"
  } else if (on_hand == 0) {
    "Stockout"
  } else if (on_hand <= point) {
    "Reorder"
  } else "Covered"

  data.frame(product, received = sum(m$received), sold, on_hand,
             stock_jpy = on_hand * product$unit_cost_jpy,
             average_jpy = average * product$unit_cost_jpy,
             cogs_jpy = sold * product$unit_cost_jpy,
             turnover = if (average > 0) sold / average else NA_real_,
             inventory_days = if (sold > 0) nrow(m) * average / sold else NA_real_,
             daily_sales = daily, daily_sd = sd(m$sold),
             cover_days = if (daily > 0) on_hand / daily else NA_real_,
             safety_units = safety, reorder_point = point, status)
}

analyze_inventory <- function(folder = "data", start = as.Date("2025-06-01"),
                              days = 30L, z = 1.645) {
  stopifnot(inherits(start, "Date"), length(start) == 1, is.finite(start),
            is.numeric(days), length(days) == 1, is.finite(days), days >= 2,
            days == floor(days), is.numeric(z), length(z) == 1, is.finite(z), z >= 0)
  numbers <- c("unit_cost_jpy", "lead_days", "opening_units")
  p <- read_feed(file.path(folder, "products.csv"),
                 c("product_id", "product_name", "abc", numbers), numbers)
  m <- read_feed(file.path(folder, "sample.csv"),
                 c("date", "product_id", "received", "sold"), c("received", "sold"))
  if (anyDuplicated(p$product_id)) stop("Duplicate product.")
  if (any(!p$abc %in% c("A","B","C")) || any(p$lead_days < 1 | p$unit_cost_jpy < 1)) {
    stop("Invalid ABC class, lead time or cost.")
  }
  dates <- as.Date(m$date, format = "%Y-%m-%d")
  if (anyNA(dates) || any(format(dates, "%Y-%m-%d") != m$date) ||
      any(dates < start | dates >= start + days)) stop("Invalid date or period.")
  if (any(!m$product_id %in% p$product_id)) stop("Unknown product.")
  if (anyDuplicated(m[c("product_id", "date")])) stop("Duplicate daily record.")
  if (nrow(m) != nrow(p) * days) stop("Incomplete daily history.")
  inventory <- do.call(rbind, lapply(seq_len(nrow(p)), function(i) {
    stock_metrics(p[i, ], m[m$product_id == p$product_id[i], ], z)
  }))
  if (any(!is.finite(inventory$reorder_point))) stop("Invalid reorder point.")
  stopifnot(with(inventory, all(opening_units + received - sold == on_hand)))

  avg <- sum(inventory$average_jpy)
  cost <- sum(inventory$cogs_jpy)
  summary <- data.frame(start, end = start + days - 1, products = nrow(p),
                        stock_jpy = sum(inventory$stock_jpy), average_jpy = avg,
                        cogs_jpy = cost, turnover = if (avg > 0) cost / avg else NA_real_,
                        inventory_days = if (cost > 0) days * avg / cost else NA_real_,
                        stockout = sum(inventory$status == "Stockout"),
                        reorder = sum(inventory$status == "Reorder"),
                        idle = sum(inventory$status == "Idle"),
                        idle_jpy = sum(inventory$stock_jpy[inventory$status == "Idle"]))
  actions <- subset(inventory, status %in% c("Stockout", "Reorder", "Idle"),
                    select = c(product_id, product_name, abc, status, on_hand,
                               reorder_point, cover_days, stock_jpy))
  priority <- match(actions$status, c("Stockout", "Reorder", "Idle"))
  actions <- actions[order(priority, actions$abc, actions$cover_days, actions$product_id), ]
  list(summary = summary, inventory = inventory, actions = actions)
}

export_inventory <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) {
    stop("Cannot create output directory: ", folder)
  }
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
