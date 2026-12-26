source("scripts/analysis.R")
tmp <- tempfile("case-")
stopifnot(dir.create(tmp))
path <- file.path(tmp, "fixture.csv")
out <- file.path(tmp, "output")
near <- function(u, v) isTRUE(all.equal(u, v, tolerance = 1e-6, check.attributes = FALSE))
x <- read_sample("data/sample.csv")
a <- analyze()
s <- a$summary
export_results(a, out)
files <- list.files(out, full.names = TRUE)
stopifnot(length(files) == length(a))
for (key in names(a)) {
  actual <- read.csv(file.path(out, paste0(key, ".csv")))
  expected <- a[[key]]
  if ("date" %in% names(expected)) expected$date <- as.character(expected$date)
  stopifnot(near(actual, expected))
}
hashes <- tools::md5sum(files)
export_results(analyze(), out)
stopifnot(identical(hashes, tools::md5sum(files)))
run <- function(input) {
  input$sales_jpy <- sprintf("%.0f", input$sales_jpy)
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
stopifnot(near(run(x[nrow(x):1, ])$summary, s))
stopifnot(nrow(a$predictions) == 30, near(s$mae_jpy[1], 18917.333333),
          s$mae_jpy[2] < s$mae_jpy[1], all(is.finite(a$predictions$xgboost)),
          near(s$mae_jpy[2], mean(abs(a$predictions$actual - a$predictions$xgboost))))
changed <- x
changed$sales_jpy[151:180] <- 0
other <- run(changed)
stopifnot(near(other$predictions[-2], a$predictions[-2]))
expect_error(x[-12, ], "Missing calendar")
expect_error(transform(x, promotion = 2), "Invalid promotion")
expect_error(x[1:89, ], "90 days")
message("PASS: UC16 metrics, edge cases, repeatability and CSV round trips.")
