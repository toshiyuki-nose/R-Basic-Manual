source("scripts/analysis.R")
results <- analyze_inventory()
export_inventory(results)
print(results$summary)
print(results$actions)
if ("--report" %in% commandArgs(trailingOnly = TRUE)) {
  rmarkdown::render("report.Rmd", output_dir = "output", quiet = TRUE)
}
