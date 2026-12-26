source("scripts/analysis.R")
tmp <- tempfile("case-")
stopifnot(dir.create(tmp))
out <- file.path(tmp, "output")
path <- file.path(tmp, "fixture.csv")
near <- function(x, y) isTRUE(all.equal(x, y, tolerance = 1e-6, check.attributes = FALSE))
x <- read_sample("data/sample.csv")
set.seed(91)
old <- .Random.seed
a <- analyze()
stopifnot(identical(old, .Random.seed))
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
bad[1, 3] <- -1
expect_error(bad, "Invalid number")
stopifnot(near(run(x[nrow(x):1, ])$summary, s))
stopifnot(identical(s$customers, c(7L,4L,4L)), nrow(a$assignments) == 15,
          near(s$recency_days, c(181/7,26.25,133.5)),
          near(sum(s$monetary_jpy * s$customers), 323000),
          near(a$diagnostics$explained_pct[2], 67.70760),
          all(diff(a$diagnostics$within_ss) <= 0),
          all(colSums(a$comparison[-1]) == s$customers))
# Prior labels are used only for the cross-tabulation.
other <- run(transform(x, segment = "Hidden"))
stopifnot(identical(other$assignments$cluster, a$assignments$cluster))
expect_error(transform(x, frequency = 1), "variation")
expect_error(transform(x, monetary_jpy = 0), "positive")
message("PASS: UC13 model checks, isolation, repeatability, invalid input and CSV round trips.")
