# Run from the repository root, including in an extracted source archive.
read_text <- function(file) readLines(file, warn = FALSE, encoding = "UTF-8")
cases <- list.files("usecases", pattern = "^uc[0-9]{2}_")
stopifnot(identical(substr(cases, 1, 5), sprintf("uc%02d_", 1:25)))
guides <- c("README.md", "usecases/README.md")
for (guide in guides) {
  lines <- read_text(guide)
  for (case in cases) {
    stopifnot(any(grepl(paste0(case, "/README.md)"), lines, fixed = TRUE)))
  }
}
chapters <- list.files("scripts", pattern = "\\.R$")
stopifnot(identical(substr(chapters, 1, 3), sprintf("%02d_", 1:24)))
for (script in chapters) {
  rows <- read_text("README.md")
  row <- rows[startsWith(rows, paste0("| ", substr(script, 1, 2), " |"))]
  stopifnot(length(row) == 1, grepl(paste0("scripts/", script, ")"), row, fixed = TRUE),
            grepl(paste0("docs/", sub("\\.R$", ".Rmd", script), ")"), row, fixed = TRUE))
}
projects <- file.path("usecases", c(cases, "_template"))
for (p in projects) {
  stopifnot(all(file.exists(file.path(p, c("README.md", "run.R", "report.Rmd",
                                            "scripts/analysis.R", "tests/test.R")))),
            length(list.files(file.path(p, "data"))) > 0)
}
stopifnot(all(file.exists(file.path(projects[c(21, 24)], "app.R"))))
sources <- c(list.files(pattern = "\\.md$"), "usecases/README.md", "usecases/check_cases.R",
             unlist(lapply(c("scripts", "docs", "apps", "tools"), list.files,
                           pattern = "\\.(R|Rmd)$", recursive = TRUE, full.names = TRUE)),
             unlist(lapply(projects, function(p) {
               c(list.files(p, pattern = "\\.(R|md|Rmd)$", full.names = TRUE),
                 list.files(file.path(p, c("scripts", "tests")), pattern = "\\.R$", full.names = TRUE))
             })))
links <- 0L
for (file in sources) {
  if (endsWith(file, ".R")) {
    parse(file, encoding = "UTF-8")
    next
  }
  lines <- read_text(file)
  matches <- unlist(regmatches(lines, gregexpr("\\]\\([^()]+\\)", lines)))
  for (match in matches) {
    target <- substring(match, 3, nchar(match) - 1)
    if (grepl("^(https?://|mailto:|#)", target)) next
    path <- file.path(dirname(file), sub("#.*", "", target))
    if (!file.exists(path) || !basename(path) %in% list.files(dirname(path), all.files = TRUE)) {
      stop("Broken local link in ", file, " -> ", target)
    }
    links <- links + 1L
  }
}
message("24 chapter pairs, 25 cases + template, ", links, " local links, ",
        sum(endsWith(sources, ".R")), " parsed R files.")

# Check the local UC16 library first, as the prediction example does.
.libPaths(c("usecases/uc16_sales_prediction/local-library", .libPaths()))
packages <- c("DBI", "RSQLite", "curl", "jsonlite", "ggplot2", "tidyr", "dplyr",
              "knitr", "rmarkdown", "shiny", "readxl", "writexl", "xgboost")
for (p in packages) {
  if (!requireNamespace(p, quietly = TRUE)) stop("Missing package: ", p)
  version <- getNamespaceVersion(p)
  message(p, " ", version)
  if (p == "xgboost") stopifnot(startsWith(version, "3."))
}
stopifnot(rmarkdown::pandoc_available())
message("Pandoc ", rmarkdown::pandoc_version())
