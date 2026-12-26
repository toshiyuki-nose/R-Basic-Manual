# Run from the case root. All test writes go to the R session's temp folder.
source("scripts/analysis.R")

sandbox <- tempfile("tickets-")
stopifnot(dir.create(sandbox))
out <- file.path(sandbox, "output")
path <- export_summary(output_dir = out)
actual <- read.csv(path, stringsAsFactors = FALSE)
stopifnot(
  identical(names(actual), c("channel", "tickets")),
  identical(actual$channel, c("Email", "Chat", "Phone")),
  identical(actual$tickets, c(18L, 15L, 9L)),
  sum(actual$tickets) == 42
)

# A second run must replace the summary without duplicating rows.
original <- readLines(path)
export_summary(output_dir = out)
stopifnot(identical(original, readLines(path)))

expect_error <- function(input, expected) {
  error <- tryCatch(export_summary(input, out), error = identity)
  stopifnot(inherits(error, "error"),
            grepl(expected, conditionMessage(error), fixed = TRUE),
            identical(original, readLines(path)))
}

fixture <- file.path(sandbox, "input.csv")
expect_error(fixture, "Input file not found")
writeLines("channel,tickets", fixture)
expect_error(fixture, "at least one batch")
writeLines(c("channel,count", "Chat,2"), fixture)
expect_error(fixture, "unique columns")
writeLines(c("channel,tickets", "  ,2"), fixture)
expect_error(fixture, "needs a channel")
for (value in c("-1", "1.5", "NA", "many", "")) {
  writeLines(c("channel,tickets", paste0("Chat,", value)), fixture)
  expect_error(fixture, "non-negative whole numbers")
}

message("PASS: totals, CSV round trip, repeat run, and invalid inputs.")
