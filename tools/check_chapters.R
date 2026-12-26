# Run from the repository root with Rscript --vanilla tools/check_chapters.R
scripts <- list.files("scripts", pattern = "\\.R$")
docs <- list.files("docs", pattern = "\\.Rmd$")
stopifnot(identical(substr(scripts, 1, 3), sprintf("%02d_", 1:24)),
          identical(docs, sub("\\.R$", ".Rmd", scripts)),
          rmarkdown::pandoc_available())
runner <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")

check_one <- function(i, knit) {
  folder <- tempfile("chapter-")
  stopifnot(dir.create(folder), file.copy(c("data", "apps"), folder, recursive = TRUE))
  path <- if (knit) file.path("docs", docs[i]) else file.path("scripts", scripts[i])
  stopifnot(dir.create(file.path(folder, dirname(path))),
            file.copy(path, file.path(folder, path)),
            file.copy("tools/chapter_assertions.R", folder))
  old <- setwd(folder)
  on.exit(setwd(old))
  log <- system2(runner, c("--vanilla", "chapter_assertions.R", path),
                 stdout = TRUE, stderr = TRUE, timeout = 120)
  if (!is.null(attr(log, "status"))) {
    message(paste(tail(log, 16), collapse = "\n"))
    return(FALSE)
  }
  warnings <- grep("warning|deprecated|error in", log, ignore.case = TRUE, value = TRUE)
  if (length(warnings)) message(paste(unique(warnings), collapse = "\n"))
  TRUE
}

results <- vapply(c(FALSE, TRUE), function(knit) {
  vapply(seq_along(scripts), function(i) {
    message(if (knit) docs[i] else scripts[i])
    check_one(i, knit)
  }, logical(1))
}, logical(24))
dimnames(results) <- list(scripts, c("script", "tutorial"))
print(colSums(results))
if (!all(results)) {
  print(results[!apply(results, 1, all), , drop = FALSE])
  stop("Chapter checks failed.")
}
