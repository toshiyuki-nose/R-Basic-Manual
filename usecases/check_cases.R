# From the repository root: Rscript --vanilla usecases/check_cases.R [--reports]
reports <- "--reports" %in% commandArgs(trailingOnly = TRUE)
cases <- list.files("usecases", pattern = "^uc[0-9]{2}_", full.names = TRUE)
cases <- cases[dir.exists(cases)]
if (!length(cases)) stop("Run from the repository root.")
runner <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")

check_case <- function(path) {
  sandbox <- tempfile("case-")
  stopifnot(dir.create(sandbox))
  required <- c("data", "scripts", "tests", "run.R", "report.Rmd")
  if (file.exists(file.path(path, "app.R"))) required <- c(required, "app.R")
  if (dir.exists(file.path(path, "local-library"))) required <- c(required, "local-library")
  stopifnot(file.copy(file.path(path, required), sandbox, recursive = TRUE))
  previous <- setwd(sandbox)
  on.exit(setwd(previous))
  if (system2(runner, c("--vanilla", "tests/test.R")) != 0) stop("Tests failed.")
  if (reports) {
    if (system2(runner, c("--vanilla", "run.R", "--report")) != 0) stop("Report failed.")
    stopifnot(file.size("output/report.html") > 0)
  }
  TRUE
}

passed <- vapply(cases, function(path) {
  message("Checking ", basename(path))
  tryCatch(check_case(path), error = function(e) {
    message(path, ": ", conditionMessage(e))
    FALSE
  })
}, logical(1))
message(sum(passed), "/", length(cases), " cases passed.")
if (!all(passed)) stop("Failed: ", paste(names(passed)[!passed], collapse = ", "))
