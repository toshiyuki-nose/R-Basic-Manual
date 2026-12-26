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
r <- a$rules
stopifnot(s$baskets == 24, s$rules == 7, all(r$from != r$to),
          all(r$support >= 0.15 & r$confidence >= 0.5),
          all.equal(r$lift[1], 16/9) == TRUE)
milk <- subset(r, from == "Milk" & to == "Coffee")
coffee <- subset(r, from == "Coffee" & to == "Milk")
stopifnot(milk$together == 7, milk$confidence == 0.7,
          coffee$confidence == 7/11, near(milk$lift, coffee$lift),
          nrow(analyze(min_support = 1)$rules) == 0,
          nrow(analyze(min_support = 0.25, min_confidence = 2/3)$rules) == 3)
expect_error(subset(x, item == "Milk"), "two distinct")
message("PASS: UC19 metrics, edge cases, repeatability and CSV round trips.")
