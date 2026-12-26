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
stopifnot(s$scored == 62, s$alerts == 6, s$spikes == 5, s$drops == 1,
          all(c(185,30,205) %in% a$alerts$orders),
          analyze(threshold = 5)$summary$alerts == 3)
later <- x
later$orders[90] <- 0
stopifnot(near(head(run(later)$scores, -1), head(a$scores, -1)))
flat <- transform(x, orders = 10)
stopifnot(run(flat)$summary$alerts == 0)
flat$orders[29] <- 11
stopifnot(run(flat)$alerts$flag[1] == "Spike", is.na(run(flat)$alerts$z[1]))
expect_error(x[-2, ], "Missing calendar")
expect_error(x[1:28, ], "28 days")
message("PASS: UC17 metrics, edge cases, repeatability and CSV round trips.")
