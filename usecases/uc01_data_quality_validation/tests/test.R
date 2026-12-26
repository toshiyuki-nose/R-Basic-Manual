# Run with Rscript --vanilla tests/test.R from the case directory.
source("scripts/analysis.R")
sandbox <- tempfile("uc01-")
stopifnot(dir.create(sandbox))
fixture <- file.path(sandbox, "orders.csv")
out <- file.path(sandbox, "output")

sample_result <- validate_orders()
s <- sample_result$summary
stopifnot(s$records == 20, s$passed == 10, s$review == 1, s$failed == 9,
          s$errors == 10, s$warnings == 1,
          identical(which(sample_result$records$status == "REVIEW"), 17L),
          identical(which(sample_result$records$status == "FAIL"), c(10:16, 18:19)))
issues <- sample_result$issues
stopifnot(identical(issues$record, c(10:19, 19L)),
          identical(issues$rule, c("duplicate", "duplicate", "required", "date",
            "integer", "range", "total", "high_volume", "chronology", "integer", "required")))
export_results(sample_result, out)
files <- list.files(out, full.names = TRUE)
stopifnot(setequal(basename(files), c("summary.csv", "issues.csv", "records.csv")))
for (name in names(sample_result)) {
  actual <- read.csv(file.path(out, paste0(name, ".csv")), na.strings = "")
  stopifnot(isTRUE(all.equal(actual, sample_result[[name]], check.attributes = FALSE)))
}
hashes <- tools::md5sum(files)
export_results(validate_orders(), out)
stopifnot(identical(hashes, tools::md5sum(files)))

header <- paste(fields, collapse = ",")
check_rows <- function(...) {
  writeLines(c(header, ...), fixture)
  validate_orders(fixture)
}
clean <- check_rows("001,2024-02-29,2024-02-29,100,0,0")
stopifnot(clean$summary$passed == 1, nrow(clean$issues) == 0,
          clean$records$order_id == "001")
export_results(clean, file.path(sandbox, "clean"))
stopifnot(nrow(read.csv(file.path(sandbox, "clean", "issues.csv"))) == 0)
both <- check_rows("B,2024-02-28,2024-02-29,101,1,99")
stopifnot(both$summary$failed == 1, both$summary$review == 0,
          both$summary$warnings == 1, both$summary$errors == 1)
bad <- check_rows(" ,2023-02-29,2023-2-28,0,1.5,NA",
                  "NA,2024-01-01,2024-01-02,1,2,2")
stopifnot(bad$summary$errors == 7,
          !any(bad$issues$rule %in% c("duplicate", "total", "chronology")))
stopifnot(validate_orders(review_limit = 120)$summary$warnings == 0)

expect_failure <- function(lines, message) {
  writeLines(lines, fixture)
  err <- tryCatch(export_results(validate_orders(fixture), out), error = identity)
  stopifnot(inherits(err, "error"), grepl(message, conditionMessage(err), fixed = TRUE),
            identical(hashes, tools::md5sum(files)))
}
expect_failure(header, "at least one order")
expect_failure(c(header, "A,1,2"), "six fields")
expect_failure(c(sub("amount", "quantity", header), "A,1,2,3,4,5"), "Expected columns")
missing <- tryCatch(validate_orders(file.path(sandbox, "absent.csv")), error = identity)
stopifnot(inherits(missing, "error"), grepl("not found", conditionMessage(missing)))
message("PASS: sample findings, exports, repeat run, boundaries, and invalid inputs.")
