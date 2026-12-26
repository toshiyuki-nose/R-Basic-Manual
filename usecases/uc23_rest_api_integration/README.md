# UC23 · REST API Integration

## Run the batch example

Use R 4.1 or newer with the packages listed below. From a terminal at the
repository root:

```sh
cd usecases/uc23_rest_api_integration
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

## Choose a data source

The default [JSON fixture](data/sample.json) contains 12 synthetic tasks.
Five are complete and seven are open. Use the jsonlite and curl packages.
Run the following from the case folder to request live demonstration data:

```sh
Rscript --vanilla run.R --live --report
```

Live mode sends a GET request to
[JSONPlaceholder](https://jsonplaceholder.typicode.com/todos?userId=1).
It sends no local records or credentials. The request uses HTTPS, disables
redirects and sets a 15-second timeout. A network error, a non-200 status,
invalid JSON or an invalid schema stops the run. There is no automatic
fallback. Live counts may change.

The expected response is a nonempty JSON array of tasks for user 1. Each
task needs a unique positive integer ID, a nonempty title and a boolean
completed flag. Only the IDs and outcomes appear in `tasks.csv`. The
`summary.csv` and HTML identify the source. Live files go to `output/live/`
so they never overwrite the fixture results. Tests use injected responses,
including HTTP 503, invalid fields, duplicates and timeouts.
