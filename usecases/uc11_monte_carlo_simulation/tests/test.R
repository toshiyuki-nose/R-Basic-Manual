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
set.seed(101)
prior <- .Random.seed
replica <- analyze()
stopifnot(identical(prior, .Random.seed), identical(replica, a),
          identical(a$distribution$observed, c(1029L,2011L,3939L,1990L,1031L)),
          near(s$exact_mean_jpy, c(13400,20600,13400)),
          near(s$exact_loss_pct, c(10,30,30)),
          all(abs(s$mean_jpy - s$exact_mean_jpy) < 3 * s$mcse_jpy),
          all(diff(s$shortage_pct) <= 0),
          !identical(analyze(seed = 7)$distribution, a$distribution))
stopifnot(near(run(transform(x, weight = weight * 2))$summary, s))
fixed <- run(data.frame(demand = 100, weight = 1))
stopifnot(all(fixed$summary$mcse_jpy == 0),
          near(fixed$summary$mean_jpy, c(17000,35000,17000)))
expect_error(transform(x, weight = 0), "positive")
expect_error(transform(x, demand = -1), "Invalid number")
stopifnot(inherits(try(analyze(trials = 1), silent = TRUE), "try-error"))
message("PASS: UC11 calculations, boundary cases, CSV round trips and repeatability.")
