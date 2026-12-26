source("scripts/analysis.R")
results <- analyze_rfm()
export_rfm(results)
print(results$summary)
print(results$segments)
if ("--report" %in% commandArgs(trailingOnly = TRUE)) {
  rmarkdown::render("report.Rmd", output_dir = "output", quiet = TRUE)
}
