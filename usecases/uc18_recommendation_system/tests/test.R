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
r <- a$recommendations
stopifnot(all(s$hits == c(6,31)), all(s$customers == 36),
          nrow(r) == 108, !anyDuplicated(r[c("customer_id","item")]),
          nrow(merge(r, subset(x, phase=="history"), by=c("customer_id","item"))) == 0)
hidden <- x
hidden$item[hidden$phase == "next"] <- "Unseen"
other <- run(hidden)
stopifnot(near(other$recommendations[1:5], r[1:5]), all(other$summary$hits == 0))
expect_error(x[-4, ], "one next")
expect_error(transform(x, phase = "bad"), "Invalid phase")
message("PASS: UC18 metrics, edge cases, repeatability and CSV round trips.")
