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
stopifnot(near(s$difference_pp, 1.6), near(s$relative_lift_pct, 16),
          near(s$p_value, 0.009952299), near(c(s$lower_pp, s$upper_pp), c(0.3837354,2.816265)),
          s$decision == "Reject H0", near(run(x[2:1, ])$summary, s))
# Independently verify the two-sided test with a pooled standard error.
pooled <- sum(x$conversions) / sum(x$users)
se <- sqrt(pooled * (1 - pooled) * sum(1 / x$users))
stopifnot(near(2 * pnorm(-abs(0.016 / se)), s$p_value))
flip <- run(transform(x, conversions = rev(conversions)))$summary
stopifnot(near(flip$difference_pp, -s$difference_pp), near(flip$p_value, s$p_value),
          near(flip$lower_pp, -s$upper_pp))
same <- run(transform(x, conversions = 500))$summary
stopifnot(same$p_value == 1, same$decision == "Do not reject H0")
expect_error(transform(x, conversions = 5001), "Invalid conversion")
expect_error(transform(x, conversions = 1), "Sparse")
expect_error(transform(x, variant = c("A","C")), "Expected variants")
message("PASS: UC12 calculations, boundary cases, CSV round trips and repeatability.")
