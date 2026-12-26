# Each row represents one batch of support tickets.
summarize_tickets <- function(input = "data/sample.csv") {
  if (!file.exists(input)) {
    stop("Input file not found: ", input)
  }
  batches <- read.csv(input, stringsAsFactors = FALSE, colClasses = "character")
  if (!all(c("channel", "tickets") %in% names(batches)) ||
      anyDuplicated(names(batches))) {
    stop("Expected unique columns including channel and tickets.")
  }
  if (nrow(batches) == 0) {
    stop("Expected at least one batch.")
  }

  batches$channel <- trimws(batches$channel)
  if (anyNA(batches$channel) || any(batches$channel == "")) {
    stop("Each batch needs a channel.")
  }
  if (anyNA(batches$tickets) || any(!grepl("^[0-9]+$", batches$tickets))) {
    stop("Ticket counts must be non-negative whole numbers.")
  }
  batches$tickets <- as.numeric(batches$tickets)
  if (!is.finite(sum(batches$tickets))) {
    stop("Ticket total is too large.")
  }

  totals <- aggregate(tickets ~ channel, batches, sum)
  totals[order(-totals$tickets, totals$channel), ]
}

export_summary <- function(input = "data/sample.csv", output_dir = "output") {
  totals <- summarize_tickets(input)
  if (!dir.exists(output_dir) && !dir.create(output_dir, recursive = TRUE)) {
    stop("Cannot create output directory: ", output_dir)
  }
  path <- file.path(output_dir, "summary.csv")
  write.csv(totals, path, row.names = FALSE)
  invisible(path)
}
