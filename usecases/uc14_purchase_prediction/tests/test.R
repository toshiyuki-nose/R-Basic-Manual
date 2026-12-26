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
p <- a$predictions
stopifnot(nrow(p) == 120, all(s$tp + s$fp + s$tn + s$fn == 120),
          all(s$auc >= 0 & s$auc <= 1), s$auc[1] == 0.5,
          all(p$baseline == mean(x$purchased[x$split == "train"])))
toy <- evaluate(c(1,0,1,0), c(0.9,0.8,0.5,0.1), "toy")
stopifnot(toy$tp == 2, toy$fp == 1, toy$auc == 0.75, toy$recall == 1)
changed <- x
changed$purchased[changed$split == "test"] <- 0
other <- run(changed)
stopifnot(identical(p[-2], other$predictions[-2]), all(is.na(other$summary$auc)))
expect_error(transform(x, purchased = 0), "two training classes")
expect_error(transform(x, purchased = 2), "binary")
expect_error(transform(x, split = "other"), "Invalid split")
stopifnot(identical(a$coefficients, other$coefficients), near(s$auc[2],0.7053571),
          near(s$brier[2],0.1907272), s$tp[2] == 12, s$fp[2] == 13,
          all(diff(a$thresholds$recall) <= 0), all(p$probability >= 0 & p$probability <= 1))
expect_error(transform(x, cart_items = visits), "Unstable")
message("PASS: UC14 model checks, isolation, repeatability, invalid input and CSV round trips.")
