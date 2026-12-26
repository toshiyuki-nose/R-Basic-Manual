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
s <- a$summary
stopifnot(near(a$routes$mean_hours, c(44.5, 39.214285714)),
          near(s$difference_hours, -5.285714), near(c(s$lower, s$upper), c(-8.310318,-2.261110)),
          near(s$p_value, 0.001399196), near(s$df, 24.36561), s$decision == "Reject H0")
x <- raw
x$route <- ifelse(x$route == "North", "South", "North")
flip <- run(x)$summary
stopifnot(near(flip$difference_hours, -s$difference_hours), near(flip$lower, -s$upper),
          near(flip$p_value, s$p_value))
x <- raw[1:6, ]
x$route <- rep(c("North","South"), 3)
x$hours <- rep(10:12, each = 2)
null <- run(x)$summary
stopifnot(null$decision == "Do not reject H0", null$p_value == 1, null$lower < 0, null$upper > 0)
expect_error(transform(x, hours = 5), "variation")
expect_error(raw[1:17, ], "at least two")
expect_error(transform(raw, hours = 0), "positive")
message("PASS: UC07 calculations, edge cases, CSV round trips and repeatability.")
