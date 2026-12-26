source("scripts/analysis.R")
tmp <- tempfile("rfm-")
stopifnot(dir.create(tmp))
out <- file.path(tmp, "output")
a <- analyze_rfm()
s <- a$summary
d <- a$segments
stopifnot(s$orders == 39, s$customers == 15, s$sales_jpy == 323000,
          s$excluded_orders == 0, as.character(s$start_date) == "2025-01-02")
labels <- c("Champions", "Active repeat", "Recent single", "Cooling", "At risk", "Inactive")
i <- match(labels, d$segment)
stopifnot(all(d$customers[i] == c(3,3,2,3,2,2)),
          all(d$sales_jpy[i] == c(120000,50000,25000,44000,75000,9000)),
          all(d$orders[i] == c(13,9,2,6,6,3)),
          d$sales_pct[i[5]] == 23.22, d$customer_pct[i[5]] == 13.33,
          identical(a$customers$segment, rep(labels, c(3,3,2,3,2,2))))
boundary <- score_rfm(c(0,30,31,90,91,179), c(1,2,3,4,4,1),
                      c(9999,10000,29999,30000,5000,30000))
stopifnot(identical(boundary$rfm, c("311","322","222","233","131","113")),
          all(boundary$segment[5:6] == "At risk"))

export_rfm(a, out)
files <- list.files(out, full.names = TRUE)
stopifnot(length(files) == 3)
for (key in names(a)) {
  copy <- read.csv(file.path(out, paste0(key, ".csv")), colClasses = "character")
  stopifnot(identical(names(copy), names(a[[key]])),
            all(mapply(function(x, y) identical(x, as.character(y)), copy, a[[key]])))
}
hashes <- tools::md5sum(files)
export_rfm(analyze_rfm(), out)
stopifnot(identical(hashes, tools::md5sum(files)))

path <- file.path(tmp, "input.csv")
header <- "order_id,customer_id,order_date,sales_jpy"
orders <- c("A,001,2025-06-30,6000", "B,001,2025-01-02,2000",
            "C,001,2025-06-30,2000", "D,002,2025-07-01,8000",
            "E,003,2025-01-01,5000")
writeLines(c(header, orders), path)
b <- analyze_rfm(path)
stopifnot(b$summary$excluded_orders == 2, b$summary$customers == 1,
          b$customers$customer_id == "001", b$customers$recency_days == 0,
          b$customers$frequency == 3, b$customers$rfm == "322",
          b$customers$monetary_jpy == 10000)
writeLines(c(header, rev(orders)), path)
stopifnot(identical(analyze_rfm(path), b))

expect_error <- function(lines, pattern) {
  writeLines(lines, path)
  err <- tryCatch(export_rfm(analyze_rfm(path), out), error = identity)
  stopifnot(inherits(err, "error"), grepl(pattern, conditionMessage(err)),
            identical(hashes, tools::md5sum(files)))
}
expect_error(header, "at least one")
expect_error(c(header, orders[4]), "No purchases")
expect_error(c(header, orders[1], orders[1]), "Duplicate")
expect_error(c(header, "A,,2025-01-02,100"), "Missing")
expect_error(c(header, "A,X,2025-02-29,100"), "Invalid order date")
expect_error(c(header, "A,X,2025-01-02,-1"), "whole yen")
expect_error(c(header, "A,X,2025-01-02,0"), "positive")
expect_error(c(header, "A,X,100"), "four fields")
expect_error(c(sub("sales_jpy","price",header), orders[1]), "Invalid header")
message("PASS: profiles, segments, thresholds, window, repeatability, exports and errors.")
