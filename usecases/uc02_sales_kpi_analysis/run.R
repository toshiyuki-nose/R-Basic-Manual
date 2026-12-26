# Run from the UC02 directory.
source("scripts/analysis.R")
results <- analyze_sales()
export_kpis(results)
print(results$summary)
if ("--report" %in% commandArgs(trailingOnly = TRUE)) {
  rmarkdown::render("report.Rmd", output_dir = "output", quiet = TRUE)
}
