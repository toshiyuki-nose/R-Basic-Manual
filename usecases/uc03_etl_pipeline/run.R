source("scripts/analysis.R")
batch <- run_pipeline()
print(batch$summary)
if ("--report" %in% commandArgs(trailingOnly = TRUE)) {
  rmarkdown::render("report.Rmd", output_dir = "output", quiet = TRUE)
}
