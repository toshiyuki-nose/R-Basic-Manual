source("scripts/analysis.R")
tmp <- tempfile("uc03-")
stopifnot(dir.create(tmp), file.copy("data", tmp, recursive = TRUE))
input <- file.path(tmp, "data")
output <- file.path(tmp, "output")
db <- file.path(output, "warehouse.sqlite")
csv <- file.path(input, "web.csv")
original <- readLines(csv)
a <- run_pipeline(input, output)
stopifnot(a$summary$extracted == 14, a$summary$accepted == 9,
          a$summary$rejected == 5, a$summary$sales_jpy == 15000,
          identical(a$rejected$reason, c("invalid_date", "duplicate_id",
            "invalid_quantity", "duplicate_id", "invalid_region")),
          a$orders$order_id[1] == "W01", a$orders$region[1] == "East",
          a$orders$order_date[5] == "2025-06-01",
          sum(a$orders$sales_jpy[a$orders$source == "store"]) == 8000)
b <- run_pipeline(input, output)
stopifnot(identical(a$orders, b$orders), identical(a$rejected, b$rejected),
          b$summary$run_id == 2)
for (key in names(b)) {
  copy <- read.csv(file.path(output, paste0(key, ".csv")), colClasses = "character",
                   na.strings = "")
  stopifnot(identical(names(copy), names(b[[key]])),
            all(mapply(function(x, y) identical(x, as.character(y)), copy, b[[key]])))
}

# Inject a failure after the old rows are deleted and the new ones inserted.
test_rollback <- function() {
  con <- DBI::dbConnect(RSQLite::SQLite(), db)
  on.exit(DBI::dbDisconnect(con))
  snapshot <- function() lapply(c("orders", "rejected", "run_log"),
                                function(table) DBI::dbReadTable(con, table))
  before <- snapshot()
  stopifnot(nrow(before[[1]]) == 9, nrow(before[[3]]) == 2)
  DBI::dbExecute(con, "CREATE TRIGGER fail_log BEFORE INSERT ON run_log
                       BEGIN SELECT RAISE(ABORT, 'forced failure'); END")
  writeLines(sub("w01", "W99", original), csv)
  err <- tryCatch(run_pipeline(input, output), error = identity)
  stopifnot(inherits(err, "error"), grepl("forced failure", conditionMessage(err)),
            identical(snapshot(), before))
  DBI::dbExecute(con, "DROP TRIGGER fail_log")
}
invisible(test_rollback())
files <- list.files(output, full.names = TRUE)
hashes <- tools::md5sum(files)
expect_failure <- function(lines, pattern) {
  writeLines(lines, csv)
  err <- tryCatch(run_pipeline(input, output), error = identity)
  stopifnot(inherits(err, "error"), grepl(pattern, conditionMessage(err)),
            identical(hashes, tools::md5sum(files)))
}
expect_failure(original[1], "Empty source")
expect_failure(sub("order_id", "wrong", original), "Invalid column names")
expect_failure(c(original, "bad,row"), "five CSV fields")
bad_store <- readxl::read_excel("data/store.xlsx")
bad_store$Price <- -1
writexl::write_xlsx(list(Orders = bad_store), file.path(input, "store.xlsx"))
expect_failure(original[c(1, 6, 8)], "No valid orders")
writeLines(original, csv)
raw <- extract_orders(input)
raw$unit_price <- "bad"
stopifnot(nrow(transform_orders(raw)$orders) == 0)
# A clean refresh must also remove stale rejections.
writexl::write_xlsx(list(Orders = readxl::read_excel("data/store.xlsx")[1:5, ]),
                    file.path(input, "store.xlsx"))
writeLines(original[1:5], csv)
clean <- run_pipeline(input, output)
stopifnot(clean$summary$accepted == 9, clean$summary$rejected == 0,
          clean$summary$run_id == 3, clean$summary$sales_jpy == 15000)
stopifnot(inherits(try(run_pipeline(file.path(tmp, "missing"), output), silent = TRUE),
                   "try-error"))
message("PASS: extraction, normalization, quarantine, exports, repeat load and rollback.")
