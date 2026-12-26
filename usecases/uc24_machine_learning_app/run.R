source("scripts/analysis.R")
results <- analyze()
export_results(results)
print(results$summary)
if ("--report" %in% commandArgs(trailingOnly = TRUE)) {
  rmarkdown::render("report.Rmd", output_dir = "output", quiet = TRUE)
}
