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
stopifnot(near(a$summary$mae, c(9.833333,5.731567,2.724233)),
          near(a$summary$rmse, c(11.035376,7.120941,3.143852)),
          near(a$coefficients$estimate, c(1.4895003,0.1284497,1.3510692)),
          nrow(a$predictions) == 6, nrow(a$residuals) == 24,
          abs(sum(a$residuals$residual)) < 1e-8,
          with(a$predictions, all(lower < multiple & multiple < upper)))
x <- raw
x$orders[x$split == "test"] <- 0
altered <- run(x)
stopifnot(identical(a$coefficients, altered$coefficients),
          identical(a$predictions[-2], altered$predictions[-2]),
          !identical(a$summary, altered$summary))
expect_error(subset(raw, split == "train"), "training stores")
expect_error(transform(raw, staff_hours = visitors * 2), "dependent")
expect_error(transform(raw, split = "other"), "Invalid split")
expect_error(transform(raw, orders = 1), "must vary")
message("PASS: UC09 calculations, edge cases, CSV round trips and repeatability.")
