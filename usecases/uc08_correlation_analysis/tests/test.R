source("scripts/analysis.R")
tmp <- tempfile("case-")
stopifnot(dir.create(tmp))
out <- file.path(tmp, "output")
path <- file.path(tmp, "fixture.csv")
near <- function(x, y) isTRUE(all.equal(x, y, tolerance = 1e-6, check.attributes = FALSE))
raw <- read_sample("data/sample.csv")
a <- analyze()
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

run <- function(x) {
  write.csv(x, path, row.names = FALSE)
  analyze(path)
}
expect_error <- function(x, pattern) {
  err <- tryCatch(export_results(run(x), out), error = identity)
  stopifnot(inherits(err, "error"), grepl(pattern, conditionMessage(err)),
            identical(hashes, tools::md5sum(files)))
}
expect_error(rbind(raw, raw[1, ]), "Duplicate ID")
bad <- raw
bad[1, 2] <- NA
expect_error(bad, "Missing value")
bad <- raw
bad[1, ncol(bad)] <- -1
expect_error(bad, "Invalid number")
stopifnot(near(a$summary$pearson, 0.3684023), near(a$summary$spearman, 0.6992481),
          a$summary$most_influential == "S120", near(a$summary$pearson_without, 0.9814779),
          nrow(a$sensitivity) == 20)
inverse <- transform(raw, orders = 1000 - visitors)
stopifnot(near(run(inverse)$summary$pearson, -1))
tied <- transform(raw, visitors = rep(1:5, each = 4), orders = rep(1:5, each = 4))
stopifnot(near(run(tied)$summary$spearman, 1))
one <- transform(raw, orders = c(1, rep(0,19)))
stopifnot(sum(is.na(run(one)$sensitivity$pearson)) == 1)
expect_error(transform(raw, orders = 1), "vary")
expect_error(raw[1:4, ], "five")
message("PASS: UC08 calculations, edge cases, CSV round trips and repeatability.")
