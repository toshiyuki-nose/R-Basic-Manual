# UC25 · End-to-End Analytics

## Run the batch example

Use R 4.1 or newer with the packages listed below. From a terminal at the
repository root:

```sh
cd usecases/uc25_end_to_end_analytics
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

## Run a complete daily pipeline

Use DBI and RSQLite for storage. The [synthetic feed](data/sample.csv)
has two columns, ISO date and sales in whole yen. One row represents one
day. Dates must be unique and valid. Sales must contain one to nine digits.
The pipeline holds invalid rows and all copies of duplicate dates. It stops
before loading if fewer than 42 valid days remain or a calendar day is missing.

1. Validate the feed. Expect 92 rows, 90 accepted days and two rejected rows.
2. Replace the daily and rejected tables in a dedicated SQLite transaction.
   Verify both tables by reading them back. Never use a shared database here.
3. Calculate sales of JPY 3,536,125 from the stored rows.
4. Withhold the last 14 days. Compare repeating the last training week twice
   with a linear trend and weekday effects. Expected daily MAE is JPY 1,673
   versus JPY 991 respectively.
5. Refit on all accepted days. The seven-day forecast totals about JPY
   323,879. Interpret prediction limits separately for each day.

The runner creates `output/analytics.sqlite` plus summary, daily, rejected,
backtest and future CSVs. Reports use the same result as the batch. Knitting
the document directly uses an in-memory database. SQLite rollback covers
the database tables. CSV and HTML writes take place after commit. Tests
force a failed insert and check that the old rows survive. The sample has
a stable weekly pattern. A single holdout cannot establish future accuracy.
