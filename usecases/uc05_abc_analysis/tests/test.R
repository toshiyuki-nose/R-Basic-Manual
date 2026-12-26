source("scripts/analysis.R")
tmp <- tempfile("abc-")
stopifnot(dir.create(tmp))
out <- file.path(tmp, "output")
a <- analyze_abc()
s <- a$summary
p <- a$products
g <- a$classes
stopifnot(s$lines == 30, s$products == 15, s$sales_jpy == 1000000,
          s$top20_products == 3, s$top20_sales_pct == 76.5,
          identical(p$product_id, sprintf("P%02d", 1:15)),
          all(p$cumulative_pct[c(4,8,15)] == c(82,95.2,100)),
          all(diff(p$sales_jpy) <= 0),
          identical(p$class, rep(c("A","B","C"), c(4,4,7))),
          all(g$products == c(4,4,7)), all(g$sales_jpy == c(820000,132000,48000)),
          all(g$sales_pct == c(82,13.2,4.8)))
export_abc(a, out)
files <- list.files(out, full.names = TRUE)
stopifnot(length(files) == 3)
for (key in names(a)) {
  copy <- read.csv(file.path(out, paste0(key, ".csv")))
  stopifnot(isTRUE(all.equal(copy, a[[key]], check.attributes = FALSE)))
}
hashes <- tools::md5sum(files)
export_abc(analyze_abc(), out)
stopifnot(identical(hashes, tools::md5sum(files)))

path <- file.path(tmp, "input.csv")
fixture <- function(values) {
  id <- seq_along(values)
  write.csv(data.frame(line_id = id, product_id = paste0("X", id),
                       product_name = "Item", sales_jpy = values), path, row.names = FALSE)
  analyze_abc(path)
}
exact <- fixture(c(80,15,5,0))
stopifnot(identical(exact$products$class, c("A","B","C","C")))
ties <- fixture(c(70,12,12,2,2,1,1))
stopifnot(identical(ties$products$class, c("A","A","A","B","B","C","C")))
lines <- readLines(path)
writeLines(c(lines[1], rev(lines[-1])), path)
stopifnot(identical(analyze_abc(path), ties))
single <- fixture(1)
stopifnot(all(single$classes$products == c(1,0,0)), single$summary$top20_sales_pct == 100)
near <- fixture(c(79999,15000,5001))
stopifnot(near$products$cumulative_pct[1] == 80, near$products$class[2] == "A")
alt <- analyze_abc(a_cut = 0.75, b_cut = 0.90)
stopifnot(all(alt$classes$products == c(3,3,9)))
stopifnot(inherits(try(analyze_abc(a_cut = 0.96), silent = TRUE), "try-error"))

header <- "line_id,product_id,product_name,sales_jpy"
expect_error <- function(rows, pattern) {
  writeLines(c(header, rows), path)
  err <- tryCatch(export_abc(analyze_abc(path), out), error = identity)
  stopifnot(inherits(err, "error"), grepl(pattern, conditionMessage(err)),
            identical(hashes, tools::md5sum(files)))
}
expect_error(character(), "at least one")
expect_error(c("1,P1,A,20","1,P2,B,30"), "Duplicate")
expect_error(c("1,P1,A,20","2,P1,B,30"), "Conflicting")
expect_error("1,,A,20", "Missing")
expect_error("1,P1,A,0", "positive")
expect_error("1,P1,A,-1", "whole yen")
expect_error("1,P1,A", "four fields")
message("PASS: totals, ranking, boundaries, ties, repeat runs, exports and errors.")
