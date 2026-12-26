# UC22 · Automated Reporting

## Run the batch example

Use R 4.1 or newer with the packages listed below. From a terminal at the
repository root:

```sh
cd usecases/uc22_automated_reporting
Rscript --vanilla run.R
Rscript --vanilla tests/test.R
```

The [runner](run.R) and [tests](tests/test.R) use the same
[analysis functions](scripts/analysis.R). For HTML, use knitr, rmarkdown
and Pandoc in the case folder:

```sh
Rscript --vanilla run.R --report
```

The command generates `output/report.html`. Knitting [report.Rmd](report.Rmd)
directly in RStudio saves HTML beside the document. Runs replace their CSVs.
Use `--report` to refresh HTML too. Earlier outputs may remain after failure.

## Generate a regional report pack

The [sample](data/sample.csv) contains 72 synthetic orders from January
through June 2025. Each unique order has an ISO date, a region (Central,
East or West), a category (Books, Home or Tech) and non-negative sales
in whole yen. The full sample has JPY 522,000 in sales and an average order
of JPY 7,250. The CSV exports are summary, monthly and orders.

One `--report` run renders the overall report and one report per region
present in the input. The runner passes one in-memory snapshot and a
region parameter to the same R Markdown template. It renders in a temporary
directory and checks that counts and sales reconcile before copying reports.

| File in output/ | Expected sales (JPY) |
|---|---:|
| report.html | 522,000 |
| report_Central.html | 188,400 |
| report_East.html | 159,600 |
| report_West.html | 174,000 |

Use `manifest.csv` as the list of files from the most recent completed
batch. Older files can remain if a region disappears. The overall row
already includes the three regional rows. Run the full rendering check with
`Rscript --vanilla tests/test.R --render`. It repeats the batch twice and
compares headings and totals. This example runs on demand. No scheduler
or external delivery is configured.
