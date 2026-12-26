# UC21 · Interactive Dashboard

## Run the batch example

Use R 4.1 or newer with the packages listed below. From a terminal at the
repository root:

```sh
cd usecases/uc21_interactive_dashboard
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

## Explore sales in Shiny

Install shiny if missing. From the repository root in the R console:

```r
shiny::runApp("usecases/uc21_interactive_dashboard")
```

Select East and Tech. Check for six orders and JPY 63,600 in sales.
Download the filtered orders, switch to West and All categories, then
reset both filters. Compare the cards with the monthly bars and table.
Use Stop in RStudio to end the local session.

The [sample](data/sample.csv) contains 72 synthetic orders from January
through June 2025. Each unique order has an ISO date, a region (Central,
East or West), a category (Books, Home or Tech) and non-negative sales
in whole yen. The full sample has JPY 522,000 in sales and an average order
of JPY 7,250. The CSV exports are summary, monthly and orders.

[app.R](app.R) shares the aggregation functions with the static report.
The HTML file is an all-region preview. Interactive filtering requires
the running app. Tests set inputs using `shiny::testServer()`.
