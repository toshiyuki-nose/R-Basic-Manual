source("scripts/analysis.R")
sandbox <- tempfile("uc02-")
stopifnot(dir.create(sandbox))
out <- file.path(sandbox, "output")
k <- analyze_sales()
m <- k$monthly
stopifnot(k$summary$sales_jpy == 320000, k$summary$orders == 30,
          k$summary$aov_jpy == 10666.67,
          identical(m$month, sprintf("2025-%02d", 1:6)),
          identical(m$sales_jpy, c(40000, 50000, 44000, 60000, 60000, 66000)),
          all(m$orders == c(4, 5, 4, 6, 5, 6)),
          identical(m$sales_mom_pct, c(NA, 25, -12, 36.36, 0, 10)),
          m$orders_mom_pct[6] == 20, m$aov_mom_pct[6] == -8.33,
          identical(k$category$category, c("Electronics", "Home", "Books")),
          identical(k$category$sales_jpy, c(157000, 115000, 48000)),
          identical(k$region$region, c("West", "Central", "East")),
          identical(k$region$sales_jpy, c(112000, 110000, 98000)))
for (d in k[c("category", "region")]) {
  stopifnot(sum(d$orders) == 30, sum(d$sales_jpy) == 320000,
            abs(sum(d$share_pct) - 100) < 0.02)
}
export_kpis(k, out)
paths <- list.files(out, full.names = TRUE)
stopifnot(length(paths) == 4)
for (key in names(k)) {
  actual <- read.csv(file.path(out, paste0(key, ".csv")))
  stopifnot(isTRUE(all.equal(actual, k[[key]], check.attributes = FALSE)))
}
hashes <- tools::md5sum(paths)
export_kpis(analyze_sales(), out)
stopifnot(identical(hashes, tools::md5sum(paths)))

path <- file.path(sandbox, "input.csv")
header <- "order_id,order_date,category,region,sales_jpy"
fixture <- function(...) {
  writeLines(c(header, ...), path)
  analyze_sales(path)
}
zero <- fixture("001,2024-02-29,A,East,0")
stopifnot(is.na(zero$category$share_pct), is.na(zero$monthly$sales_mom_pct))
edge <- fixture("1,2025-04-01,A,East,50", "2,2024-12-31,A,West,0",
                "3,2025-01-01,B,East,10", "4,2025-02-01,B,West,20")
stopifnot(identical(edge$monthly$sales_mom_pct, c(NA, NA, 100, NA)),
          identical(edge$monthly$orders_mom_pct, c(NA, 0, 0, NA)))

expect_failure <- function(rows, pattern) {
  writeLines(rows, path)
  err <- tryCatch(export_kpis(analyze_sales(path), out), error = identity)
  stopifnot(inherits(err, "error"), grepl(pattern, conditionMessage(err)),
            identical(hashes, tools::md5sum(paths)))
}
row <- "1,2025-01-01,A,East,100"
expect_failure(header, "at least one")
expect_failure(c(header, row, row), "Duplicate")
expect_failure(c(header, "1,2025-02-29,A,East,100"), "Invalid order date")
expect_failure(c(header, "1,2025-01-01, ,East,100"), "Missing")
expect_failure(c(header, "1,2025-01-01,A,East,-1"), "whole yen")
expect_failure(c(header, "1,2025-01-01,A,East"), "five fields")
expect_failure(c(sub("sales_jpy", "amount", header), row), "Invalid header")
stopifnot(inherits(try(analyze_sales(file.path(sandbox, "absent")), silent = TRUE), "try-error"))
message("PASS: KPIs, reconciliation, CSVs, repeat runs, date gaps and input validation.")
