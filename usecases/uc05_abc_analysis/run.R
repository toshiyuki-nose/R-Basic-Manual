source("scripts/analysis.R")
results <- analyze_abc()
export_abc(results)
print(results$summary)
print(results$classes)
if ("--report" %in% commandArgs(trailingOnly = TRUE)) {
  rmarkdown::render("report.Rmd", output_dir = "output", quiet = TRUE)
}
