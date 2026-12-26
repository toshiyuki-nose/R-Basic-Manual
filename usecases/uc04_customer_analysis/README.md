# UC04 · Customer Analysis with RFM

Which customers bought recently, which bought repeatedly, and which spent
the most? Use three measurements to describe purchase behavior and decide
which groups merit a closer look. This independent case uses synthetic data.

## Run the case

From a terminal at the repository root:

```sh
cd usecases/uc04_customer_analysis
Rscript --vanilla run.R
Rscript --vanilla tests/test.R
```

Use R 4.1 or newer. The [runner](run.R), [analysis](scripts/analysis.R)
and [tests](tests/test.R) use the standard R distribution. To generate
the HTML report, use knitr, rmarkdown and Pandoc in the same folder:

```sh
Rscript --vanilla run.R --report
```

You can also knit [report.Rmd](report.Rmd) in RStudio. The Knit button
saves HTML beside the document. The command above saves it under
`output/`. Both read [the sample CSV](data/sample.csv) directly.

## Input contract and time window

Each UTF-8 CSV row represents one completed purchase. Exclude cancellations,
returns and refunds before analysis. Use the following four headers.

| Field | Requirement |
|---|---|
| order_id | Unique case-sensitive order ID, including for same-day purchases |
| customer_id | Stable, case-sensitive pseudonymous customer ID |
| order_date | Valid date written as YYYY-MM-DD |
| sales_jpy | Positive whole yen, written as digits without separators |

Outer whitespace is trimmed. Blank fields, literal NA values, duplicate order
IDs and invalid dates or amounts stop the analysis before export. Validation
covers the entire file. After validation the analysis includes purchases from
**2025-01-02 through 2025-06-30**, both inclusive. The fixed reference date
makes the example reproducible. Orders outside these 180 days are counted
separately. Customers without an order in the window are absent. An empty
window stops the run. Previous files may remain after a failed run.

## Step 1 · Calculate and score RFM

| Measure | Definition | Score 1 | Score 2 | Score 3 |
|---|---|---|---|---|
| Recency | Days from last purchase to reference date | 91–179 | 31–90 | 0–30 |
| Frequency | Distinct orders in the window | 1 | 2–3 | 4 or more |
| Monetary | Total spend in JPY in the window | Below 10,000 | 10,000–29,999 | 30,000 or more |

A purchase on the reference day has recency zero. Two orders on one day
count twice. Concatenate the scores in R, F, M order to form a profile
code. Do not add the digits. C112 last purchased 91 days ago, placed four
orders and spent JPY 35,000. Its profile is **133**.

## Step 2 · Assign one segment per customer

| Segment | Rule | Example follow-up question |
|---|---|---|
| Champions | R=3, F=3, M=3 | Which products drive repeat purchases? |
| Active repeat | R=3 and F at least 2, excluding Champions | What encourages another order? |
| Recent single | R=3 and F=1 | Was this the first purchase ever or only in this window? |
| Cooling | R=2 | Is the gap longer than the normal repurchase interval? |
| At risk | R=1 and either F=3 or M=3 | What changed since the last high-value purchase? |
| Inactive | R=1, F below 3 and M below 3 | Is demand seasonal? |

These thresholds are teaching assumptions. Calibrate them against actual
purchase cycles before business use. The labels describe historical behavior
and provide no estimate of churn probability.

## Step 3 · Verify and interpret

| Generated file | Expected result |
|---|---|
| `output/summary.csv` | 15 customers, 39 orders, JPY 323,000, zero excluded orders |
| `output/customers.csv` | One row per customer with raw metrics, scores, code and segment |
| `output/segments.csv` | Six observed segments with customer, order and sales totals and shares |
| `output/report.html` | Optional comparison chart and customer profiles |

The three Champions represent 20% of customers and 37.15% of sales.
The two At risk customers account for JPY 75,000 in past purchases.
Compare C112 and C113 to see how different profiles can reach the same
segment. Shares are rounded independently to two decimals.

Runs replace the CSV files. Include `--report` to refresh the HTML as well.
Tests use temporary files and verify the thresholds, window boundaries,
same-day orders, input errors, repeat runs and CSV round trips.

## Practice

In an R console at the case root, move the window forward one day without
overwriting the sample outputs:

```r
source("scripts/analysis.R")
tomorrow <- analyze_rfm(as_of = as.Date("2025-07-01"))
tomorrow$summary
subset(tomorrow$customers, customer_id %in% c("C102", "C110", "C115"))
```

Explain why C102 and C110 move to different segments and why C115 disappears.
The window moves at both ends.
