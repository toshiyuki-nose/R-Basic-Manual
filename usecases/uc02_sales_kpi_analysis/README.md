# UC02 · Sales KPI Analysis

Did sales rise because customers placed more orders, or because the average
order was larger? Build a monthly sales review and compare the category and
regional mix. This example runs independently of UC01.

## Run the example

From a terminal at the repository root:

```sh
cd usecases/uc02_sales_kpi_analysis
Rscript --vanilla run.R
Rscript --vanilla tests/test.R
```

Use R 4.1 or newer. The [runner](run.R), [analysis](scripts/analysis.R)
and [tests](tests/test.R) use the standard R distribution. For an HTML report
you also need knitr, rmarkdown and Pandoc. From the same folder run:

```sh
Rscript --vanilla run.R --report
```

You can also open [report.Rmd](report.Rmd) in RStudio and click **Knit**.
That places the HTML beside the document. The command above places it
under `output/`. Both read the CSV directly.

## Input contract

[Sample data](data/sample.csv) contains 30 synthetic completed orders for
January through June 2025. Each row is one whole order assigned to a
single category and region. Exclude returns and cancellations. Do not
supply line items with repeated order IDs.

| Column | Meaning |
|---|---|
| `order_id` | Unique, case-sensitive text. Leading zeros are preserved. |
| `order_date` | Calendar date in YYYY-MM-DD format. |
| `category` | Product category for the order. |
| `region` | Sales territory. |
| `sales_jpy` | Order revenue in non-negative whole yen, using digits only. |

Use a UTF-8 CSV with these five headers. The reader trims outer whitespace,
skips empty lines and rejects blank fields and literal NA values. A missing
file, invalid structure, or invalid order stops the run before export.
Existing results may belong to a previous run.

## KPI definitions

| KPI | Calculation |
|---|---|
| Sales | Sum of order revenue in JPY. |
| Orders | Count of rows after checking that order IDs are unique. |
| Average order value (AOV) | Sales divided by orders within the group. |
| Month-over-month change (MoM) | 100 × (current / previous calendar month − 1). |
| Sales share | 100 × group sales / total sales for the full period. |

Overall AOV uses all orders. Averaging the monthly AOVs would give the
same weight to months with different volumes. Growth uses unrounded AOVs.
AOV and percentages are rounded to two decimals for export. Rounded shares
can differ slightly from 100% in total.

Only observed months appear. Missing months do not imply zero sales.
Growth is blank in CSV and N/A in HTML for the first month, after a gap,
or when the previous value is zero. Shares are undefined when total revenue
is zero. Check that both months are complete before interpreting a change.

## Expected outputs

| File | Check |
|---|---|
| `output/summary.csv` | JPY 320,000 from 30 orders. Overall AOV is JPY 10,666.67. |
| `output/monthly.csv` | Six rows with all three KPIs and their MoM rates. |
| `output/category.csv` | Electronics leads with JPY 157,000 (49.06%). |
| `output/region.csv` | West leads with JPY 112,000 (35%). |
| `output/report.html` | Optional charts, tables and interpretation. |

Each run replaces the four CSVs. Include `--report` to refresh the HTML.
The tests use a temporary directory to check expected values, subtotals,
repeatability, CSV round trips, invalid inputs and calendar boundaries.

## Interpret the results

May and June illustrate two different patterns. In May, orders fell from
six to five while AOV rose from JPY 10,000 to JPY 12,000. Revenue held
at JPY 60,000. In June, six orders at JPY 11,000 generated JPY 66,000.
The 20% rise in volume more than offset the 8.33% fall in AOV.

Try explaining why Home has the most orders while Electronics earns the
most revenue. Compare their AOVs in the category table. The dataset has
no cost or customer information, so it cannot establish profit or retention.
