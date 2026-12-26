source("scripts/analysis.R")
tmp <- tempfile("inventory-")
stopifnot(dir.create(tmp), file.copy("data", tmp, recursive = TRUE))
folder <- file.path(tmp, "data")
out <- file.path(tmp, "output")
a <- analyze_inventory(folder)
s <- a$summary
p <- a$inventory
stopifnot(s$products == 15, s$stock_jpy == 543900, s$cogs_jpy == 2881550,
          s$average_jpy == 1503185, abs(s$turnover - 1.916963) < 1e-6,
          abs(s$inventory_days - 15.649754) < 1e-6,
          s$stockout == 1, s$reorder == 5, s$idle == 2, s$idle_jpy == 13800,
          identical(a$actions$product_id, c("P02","P04","P01","P06","P12","P09","P10","P14")),
          p$safety_units[1] == 0, p$on_hand[1] == p$reorder_point[1],
          p$safety_units[4] == 3, p$reorder_point[4] == 18, p$cover_days[4] == 2.4,
          p$status[3] == "Covered", p$status[15] == "No activity",
          is.na(p$turnover[15]), is.na(p$cover_days[10]), p$turnover[10] == 0)
export_inventory(a, out)
files <- list.files(out, full.names = TRUE)
stopifnot(length(files) == 3)
for (key in names(a)) {
  actual <- read.csv(file.path(out, paste0(key, ".csv")))
  expected <- a[[key]]
  if (key == "summary") {
    expected$start <- as.character(expected$start)
    expected$end <- as.character(expected$end)
  }
  stopifnot(isTRUE(all.equal(actual, expected, check.attributes = FALSE)))
}
hashes <- tools::md5sum(files)
path <- file.path(folder, "sample.csv")
lines <- readLines(path)
writeLines(c(lines[1], rev(lines[-1])), path)
export_inventory(analyze_inventory(folder), out)
stopifnot(identical(hashes, tools::md5sum(files)))

expect_error <- function(rows, pattern) {
  writeLines(rows, path)
  err <- tryCatch(export_inventory(analyze_inventory(folder), out), error = identity)
  stopifnot(inherits(err, "error"), grepl(pattern, conditionMessage(err)),
            identical(hashes, tools::md5sum(files)))
}
expect_error(lines[-2], "Incomplete")
expect_error(c(lines, lines[2]), "Duplicate daily")
expect_error(sub("P01", "ZZZ", lines), "Unknown product")
expect_error(sub("2025-06-01", "2025-06-31", lines), "Invalid date")
expect_error(replace(lines, 2, "2025-06-01,P01,0,49"), "Negative stock")
expect_error(replace(lines, 2, "2025-06-01,P01,-1,2"), "whole number")
expect_error(replace(lines, 2, "2025-06-01,P01,,2"), "Missing value")
writeLines(lines, path)
master <- file.path(folder, "products.csv")
products <- readLines(master)
writeLines(c(products, products[2]), master)
expect_error(lines, "Duplicate product")
writeLines(replace(products, 2, "P01,Monitor,A,20000,0,48"), master)
expect_error(lines, "Invalid ABC")
writeLines(products[1:2], master)
writeLines(c(lines[1], "2025-06-01,P01,0,2", "2025-06-02,P01,0,4"), path)
tiny <- analyze_inventory(folder, days = 2, z = 0)
stopifnot(tiny$summary$average_jpy == 45.5 * 20000,
          tiny$inventory$reorder_point == 12, nrow(tiny$actions) == 0)
writeLines(c(lines[1], "2025-06-01,P01,0,0", "2025-06-02,P01,0,0"), path)
idle <- analyze_inventory(folder, days = 2)
stopifnot(idle$summary$turnover == 0, is.na(idle$summary$inventory_days))
message("PASS: stock balances, turnover, coverage, replenishment, idle items and input errors.")
