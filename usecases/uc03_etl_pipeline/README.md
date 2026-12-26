# UC03 · ETL Pipeline

Combine web and store orders into a local SQLite database. Learn how to
standardize different source formats, isolate invalid records, and verify a
load before committing it. This example uses synthetic data and runs
independently of the other use cases.

## Quick start

Use R 4.1 or newer with DBI, RSQLite and readxl. Tests also use writexl
to build temporary workbooks. HTML rendering requires knitr, rmarkdown
and Pandoc. Run the following from a terminal at the repository root:

```sh
cd usecases/uc03_etl_pipeline
Rscript --vanilla tests/test.R
Rscript --vanilla run.R --report
```

For a database and CSVs only, run `Rscript --vanilla run.R`. In RStudio,
open [report.Rmd](report.Rmd) after a successful load and click **Knit**.
Knitting reads the last committed snapshot without loading the feeds again.
The Knit button places HTML beside the document. The command above writes
it to `output/`.

## 1. Extract

Each source contains one row per order and must supply a complete batch.
The [runner](run.R) calls the [pipeline functions](scripts/analysis.R)
from the case directory. Column order may vary. Use the exact headers below.

| [Web CSV](data/web.csv) | [Store workbook](data/store.xlsx), sheet Orders | Meaning |
|---|---|---|
| order_id | ID | Order identifier shared across channels |
| order_date | Date | Text date, YYYY-MM-DD or YYYY/MM/DD |
| region | Area | East, West or Central |
| quantity | Units | Number of units |
| unit_price | Price | Price per unit in whole yen |

Use UTF-8 for the CSV, one record per line, and text cells for workbook
IDs and dates. Both feeds are read as text to preserve leading zeros.
Source record numbers start at one after the header.

## 2. Transform and validate

- Trim whitespace, uppercase IDs, standardize region labels and convert
  dates to ISO format. Reject invalid calendar dates.
- Require alphanumeric ASCII IDs. Hold every occurrence of a repeated ID,
  even when casing differs across sources.
- Accept one to seven decimal digits for units and price. Units must be
  positive. Price may be zero. Compute sales as quantity times unit price.
- Retain the source and record number in both destinations. A rejected row
  keeps its trimmed input values and all reason codes separated by `|`.

## 3. Load and verify

The first run creates a dedicated `output/warehouse.sqlite`. Use this
database only for the exercise. Each run replaces the contents of
`orders` and `rejected` and appends one successful entry to `run_log`.
Supply both complete feeds on every run. Orders omitted from a later
snapshot disappear from the current tables.

The transaction reads both tables back, checks the rows, and reconciles
counts and sales before committing. A database error rolls back all three
tables. Missing files, invalid headers, empty sources or a batch without
valid orders stop the load. Partial rejection is a successful run.

CSVs and HTML are generated **after** the database commit. If export or
rendering fails, the database can be newer than the files. Check the run
ID and timestamp in the report and summary before using them together.

## Expected results

| Source | Extracted | Loaded | Rejected | Loaded sales (JPY) |
|---|---:|---:|---:|---:|
| Web | 7 | 4 | 3 | 7,000 |
| Store | 7 | 5 | 2 | 8,000 |
| Total | 14 | 9 | 5 | 15,000 |

Check `output/orders.csv`, `output/rejected.csv`, `output/summary.csv`
and the optional `output/report.html`. Both copies of D01 are held.
The other findings are an impossible date, a negative quantity and a
missing region. The sales figure excludes all five records.

Run these queries in a SQLite client against the case database:

```sql
SELECT source, COUNT(*) AS orders, SUM(sales_jpy) AS sales
FROM orders GROUP BY source;

SELECT source, record, order_id, reason FROM rejected;
SELECT * FROM run_log ORDER BY run_id DESC;
```

## Practice

The [tests](tests/test.R) work on temporary copies. They include a forced
failure during the final audit insert to verify rollback. Try the following
in a disposable copy of this case:

1. Change the impossible date in the web feed to 2025-06-30.
2. Reload both sources. Expect ten accepted orders and JPY 15,800.
3. Repeat the same load. Only the run history should grow.
