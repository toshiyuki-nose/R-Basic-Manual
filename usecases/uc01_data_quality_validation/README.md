# UC01 · Data Quality Validation

Can the sales team use a shipment file for reporting? This exercise checks
a synthetic batch before aggregation. It preserves the input and gives the
data owner a list of records to investigate.

## Run the example

From the repository root, open a terminal and run:

```sh
cd usecases/uc01_data_quality_validation
Rscript --vanilla run.R
Rscript --vanilla tests/test.R
```

Use R 4.1 or newer. The [runner](run.R), [validation functions](scripts/analysis.R)
and [tests](tests/test.R) use base R and the standard R distribution.
For an HTML report, use an R session with `rmarkdown`, `knitr`, and Pandoc.
From the same folder, run:

```sh
Rscript --vanilla run.R --report
```

Alternatively, open [report.Rmd](report.Rmd) in RStudio and click **Knit**.
The Knit button saves HTML beside the document. The command above saves
it under `output/` alongside the CSV files.

## Input and assumptions

[Sample CSV](data/sample.csv) has 20 fictional orders, including intentional
errors. Use one line per shipped order, a UTF-8 header, and the six columns
below. Column order is flexible. Blank lines are skipped. The validator
reads values as text, trims outer whitespace, and treats blank values and
the literal `NA` as missing. All six fields are required.

| Field | Rule |
|---|---|
| `order_id` | Unique, case-sensitive text. Flag every occurrence of a repeated ID. |
| `order_date` | Real calendar date in YYYY-MM-DD format. |
| `ship_date` | Same format. Shipment may occur on or after the order date. |
| `quantity` | Whole units from 1 to 1,000,000. Review quantities above 100. |
| `unit_price` | Whole yen from 0 to 1,000,000,000. |
| `amount` | Whole yen from 0 to 1,000,000,000,000,000. Must equal quantity times unit price. |

Use plain integer digits without separators. The sample assumes no taxes,
discounts, or returns. The numeric caps keep multiplication exact. The
100-unit threshold is an illustrative business rule for unusual volume.
For a different threshold, try `validate_orders(review_limit = 120)` after
running `source("scripts/analysis.R")` in R.

## Read the results

| Generated file | What to check |
|---|---|
| `output/summary.csv` | Counts of records by status and findings by severity. |
| `output/records.csv` | One status per input record, in source order. |
| `output/issues.csv` | Record number, order ID, field, trimmed value, rule, severity, and reason. |
| `output/report.html` | Optional overview, chart, and findings table. |

Record numbers start at 1 after the header. Blank values in the issue list
represent missing data. A failed type or range check skips dependent checks
to avoid misleading secondary errors.

| Status | Expected records | Interpretation |
|---|---:|---|
| PASS | 10 | All checks passed. |
| REVIEW | 1 | A warning requires confirmation. Record 17 has 120 units. |
| FAIL | 9 | At least one error requires investigation. |

The sample has **10 errors and 1 warning**. Records 10 and 11 share ID
`A010`. Record 19 has two errors, a missing ID and an invalid amount.
An error takes precedence over a warning in the record status. Compare
the duplicates against the source before deciding which to keep.

## Repeat and verify

Each successful run replaces the three CSV files. Use `--report` to refresh
the HTML as well. A completed check returns exit code 0 even when data
fails validation. Inspect the summary before using the batch. A missing
file, invalid header, inconsistent field count, or empty batch stops the
run before export. Existing results may then belong to an earlier batch.

Tests use temporary files and check the sample totals, rule assignments,
CSV round trips, repeat runs, boundary values, and malformed inputs.
To experiment with a second file, leave the sample intact and use:

```r
source("scripts/analysis.R")
audit <- validate_orders("data/another_batch.csv")
audit$summary
audit$issues
```

Use synthetic data for exercises. The exports include source values.
When inspecting CSV files in a spreadsheet, import ID and value columns
as text to preserve leading zeros and prevent formula evaluation.
