# Run from the directory containing this file.
source("scripts/analysis.R")
path <- export_summary()
message("Wrote ", path)
