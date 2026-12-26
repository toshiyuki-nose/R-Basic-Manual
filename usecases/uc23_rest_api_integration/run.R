source("scripts/analysis.R")
args <- commandArgs(trailingOnly = TRUE)
live <- "--live" %in% args
folder <- if (live) "output/live" else "output"
results <- analyze(live = live)
export_results(results, folder)
print(results$summary)
if ("--report" %in% args) {
  rmarkdown::render("report.Rmd", output_dir = folder,
                    params = list(snapshot = results), quiet = TRUE)
}
