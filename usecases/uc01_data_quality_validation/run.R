# Run from the UC01 folder. Findings are data, not execution errors.
source("scripts/analysis.R")
results <- validate_orders()
export_results(results)
print(results$summary)
if ("--report" %in% commandArgs(trailingOnly = TRUE)) {
  rmarkdown::render("report.Rmd", output_dir = "output", quiet = TRUE)
}
