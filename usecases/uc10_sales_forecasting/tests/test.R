source("scripts/analysis.R")
tmp <- tempfile("case-")
stopifnot(dir.create(tmp))
out <- file.path(tmp, "output")
path <- file.path(tmp, "fixture.csv")
near <- function(x, y) isTRUE(all.equal(x, y, tolerance = 1e-6, check.attributes = FALSE))
x <- read_sample("data/sample.csv")
a <- analyze()
s <- a$summary
export_results(a, out)
files <- list.files(out, full.names = TRUE)
stopifnot(length(files) == length(a))
for (key in names(a)) {
  actual <- read.csv(file.path(out, paste0(key, ".csv")))
  stopifnot(near(actual, a[[key]]))
}
hashes <- tools::md5sum(files)
export_results(analyze(), out)
stopifnot(identical(hashes, tools::md5sum(files)))

run <- function(input) {
  write.csv(input, path, row.names = FALSE)
  analyze(path)
}
expect_error <- function(input, pattern) {
  err <- tryCatch(export_results(run(input), out), error = identity)
  stopifnot(inherits(err, "error"), grepl(pattern, conditionMessage(err)),
            identical(hashes, tools::md5sum(files)))
}
expect_error(rbind(x, x[1, ]), "Duplicate")
bad <- x
bad[1, 2] <- NA
expect_error(bad, "Missing value")
bad <- x
bad[1, ncol(bad)] <- -1
expect_error(bad, "Invalid number")
b <- a$backtest
f <- a$future
stopifnot(nrow(b) == 12, b$month[1] == "2025-01", b$month[12] == "2025-12",
          nrow(f) == 6, f$month[1] == "2026-01", f$month[6] == "2026-06",
          near(s$mae_jpy, c(47083.33333, 5472.22222)),
          near(s$rmse_jpy, c(47839.140, 7577.379)),
          near(f$forecast[1], 484145.8333), all(f$lower < f$forecast & f$forecast < f$upper),
          all(b$seasonal_naive == x$sales_jpy[25:36]))
# Future outcomes must never change the original holdout forecasts.
changed <- x
changed$sales_jpy[37:48] <- changed$sales_jpy[37:48] + 10000
other <- run(changed)
stopifnot(near(other$backtest[-5], b[-5]), !near(other$summary, s),
          near(run(x[48:1, ])$summary, s))
expect_error(x[-10, ], "Missing calendar")
expect_error(x[1:35, ], "36 months")
expect_error(transform(x, month = sub("2022-01", "2022-13", month)), "Invalid month")
message("PASS: UC10 calculations, boundary cases, CSV round trips and repeatability.")
