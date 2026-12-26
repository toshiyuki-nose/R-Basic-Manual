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
stopifnot(s$tickets == 24, s$topics == 3, s$tokens == 73, s$vocabulary == 30,
          identical(subset(a$keywords, position == 1)$term, c("account","refund","parcel")),
          near(subset(a$frequencies, term == "charge")$idf, 1 + log(25/5)),
          !any(a$frequencies$term %in% c("the","my","please")))
tiny <- run(data.frame(ticket_id=c("T1","T2"),topic="Test",text=c("Pay! PAY.","pay")))
stopifnot(tiny$frequencies$occurrences == 3, tiny$frequencies$tickets == 2,
          tiny$keywords$score == 1)
expect_error(transform(x, text = "THE and !"), "usable words")
message("PASS: UC20 metrics, edge cases, repeatability and CSV round trips.")
