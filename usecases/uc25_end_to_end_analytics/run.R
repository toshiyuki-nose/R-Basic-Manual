source("scripts/analysis.R")
dir.create("output", showWarnings = FALSE)
results <- analyze(database="output/analytics.sqlite")
export_results(results)
print(results$summary)
if ("--report" %in% commandArgs(trailingOnly=TRUE)) {
  rmarkdown::render("report.Rmd", params=list(snapshot=results), output_dir="output", quiet=TRUE)
}
