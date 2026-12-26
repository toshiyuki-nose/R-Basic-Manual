# R Basic Manual v1.0.0 · Release candidate

This is a draft for owner review. No release date has been set.

## What is included

- [24 chapter pairs](README.md) covering R fundamentals through retail analysis.
- [25 independent projects](usecases/README.md) with English instructions,
  sample inputs, analysis code, automated tests and R Markdown reports.
- Three interactive Shiny examples in Chapter 22, UC21 and UC24.
- A [working template](usecases/_template/README.md) for additional projects.
- Consistent Chapter 19 export names, project-relative inputs and read-only
  access to the Chapter 20 sample database.

The source ZIP excludes generated results, installed libraries, personal R
settings, Git metadata and the repository's reference PDF. Extract it into
a new folder. Open the project file with a fresh R session. For a quick
check, run `source("scripts/01_hello_r.R")` and verify `result == 30`.

## Tested environment

Windows, R 4.4.3 and Pandoc 3.8.3. These are observed versions, not a
dependency lock. The first chapters can be studied without the full stack.

| Area | Direct dependencies tested |
|---|---|
| Chapters and graphics | dplyr 1.1.4, tidyr 1.3.1, ggplot2 3.5.1 |
| Workbooks | readxl 1.4.5, writexl 1.5.4 |
| Storage | DBI 1.2.3, RSQLite 2.4.6 |
| HTML | knitr 1.50, rmarkdown 2.29 |
| Applications | shiny 1.12.1 |
| API integration | curl 6.4.0, jsonlite 2.0.0 |
| Sales prediction | xgboost 3.2.1.1 |

Use a project-specific R library for missing packages. For UC16 follow the
[case setup](usecases/uc16_sales_prediction/README.md) before running all
checks. Setup may require network access. Make sure the terminal can find
Rscript and Pandoc. If only RStudio provides Pandoc, point the session's
`RSTUDIO_PANDOC` at the directory containing the executable.

## Verify from the project root

```sh
Rscript --vanilla tools/check_release.R
Rscript --vanilla tools/check_chapters.R
Rscript --vanilla usecases/check_cases.R --reports
```

1. Check the chapter and project indexes, local Markdown links, R syntax,
   direct dependencies and Pandoc. Expect 24 chapters and 25 numbered cases.
2. Run 24 scripts and render 24 tutorials in separate disposable copies.
   Additional checks cover the Chapter 01 result, Chapter 19 file contents,
   Chapter 20 read-only access and cleanup, Chapter 22 reactive filters and
   Chapter 24 totals (23 transactions and JPY 194,700).
3. Run each case's tests and report pipeline. Expect 25/25. UC22 produces
   three regional reports in addition to its overall report. UC23 uses its
   offline fixture. The Shiny tests exercise server logic. For visual review
   use the launch commands in the [manual](README.md).

## Known limitations

- Chapter 18 deliberately illustrates a chi-squared approximation warning
  for small expected counts. Discuss the assumptions before interpreting it.
- This combination of Pandoc and rmarkdown warns about the deprecated
  `--no-highlight` option. HTML generation completes.
- Sample results illustrate methods. Forecasts and classification scores
  describe the supplied examples. Live UC23 results can change.
- Schedulers, public hosting and distribution of prebuilt R libraries are
  outside the scope of this release.

## Before publication

- Review source changes and sample provenance. Decide on licensing and
  confirm redistribution rights before publishing. The tracked reference
  PDF may still appear in automatic Git source archives.
- Verify the final candidate from a clean extraction with the dependencies
  above. Review any platform-specific warnings.
- After owner approval, record the release date and approved revision,
  regenerate the archive and checksum, and verify the published contents.
