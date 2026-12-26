# Optional one-time setup. Keep runtime packages inside this case.
if (!requireNamespace("xgboost", quietly = TRUE)) {
  dir.create("local-library", showWarnings = FALSE)
  install.packages("xgboost", lib = "local-library", repos = "https://cloud.r-project.org")
  loadNamespace("xgboost", lib.loc = "local-library")
}
