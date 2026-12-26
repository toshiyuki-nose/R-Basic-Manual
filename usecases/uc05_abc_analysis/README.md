# UC05 · ABC and Pareto analysis

Which products account for most sales? Rank office supplies by revenue,
measure concentration, and build a review list. This independent exercise
uses 30 synthetic sales lines for 15 products in a single reporting period.

## Quick start

From a terminal at the repository root:

```sh
cd usecases/uc05_abc_analysis
Rscript --vanilla run.R
Rscript --vanilla tests/test.R
```

Use R 4.1 or newer. The [runner](run.R), [analysis](scripts/analysis.R)
and [tests](tests/test.R) use the standard R distribution. For the HTML
report, use knitr, rmarkdown and Pandoc. From the same folder run:

```sh
Rscript --vanilla run.R --report
```

Alternatively, knit [report.Rmd](report.Rmd) in RStudio. That places the
HTML beside the document. The command above saves it under `output/`.
The report reads the sample directly.

## Source data

[Sample CSV](data/sample.csv) uses UTF-8. Use one row per sales line and
select a single reporting period before importing. Exclude returns.

| Field | Rule |
|---|---|
| line_id | Unique, case-sensitive line identifier |
| product_id | Stable, case-sensitive product identifier |
| product_name | One consistent name for each product ID |
| sales_jpy | Line revenue in non-negative whole yen, digits only |

Outer whitespace is trimmed. Blank fields and literal NA values are invalid.
At least one line must have positive sales. A zero-revenue product may be
included explicitly. Products absent from the file are outside the analysis.

## Method

1. Sum sales for each product. Sort by descending revenue, then by product ID
   for a reproducible display order.
2. Divide each product's sales by total sales. The Pareto line shows the
   running total of those shares. Its last point must reach 100%.
3. Group products with equal sales. Calculate the revenue share contributed
   by all products with strictly higher sales. Assign the entire group using
   the table below, before rounding percentages for display.

| Revenue share before the group | Class | Example review |
|---|---|---|
| Below 80% | A | Check supply constraints and availability first |
| 80% to below 95% | B | Monitor changes in sales rank |
| 95% or more | C | Check margins and complementary product roles |

The group that reaches a target stays in its current class. If the running
share is exactly 80%, the next group starts in B. A large group may cross
both cutoffs and leave B empty. The summary retains all three classes.

The separate 80/20 check takes the highest-selling 20% of the product count,
rounded up to a whole product. It uses a fixed count even for equal sales.
The observed share can differ from 80%. This exercise measures revenue
concentration. Profit analysis would also require costs.

## Expected results

| Generated file | Check |
|---|---|
| `output/summary.csv` | JPY 1,000,000 overall. The top three products contribute 76.50%. |
| `output/products.csv` | 15 ranked products. Keyboard brings cumulative sales to 82%. Mouse brings them to 95.20%. |
| `output/classes.csv` | A has 4 products, B has 4 and C has 7. Shares are 82%, 13.2% and 4.8%. |
| `output/report.html` | Optional Pareto chart, class summary and product ranking. |

Each run replaces the CSVs. Include `--report` to refresh the HTML too.
Invalid input stops analysis before export. Earlier results can remain on disk.
Tests use temporary files to check totals, tie handling, cutoff boundaries,
invalid inputs, repeat runs and CSV round trips.

## Practice

Try different cutoffs in an R console in this folder:

```r
source("scripts/analysis.R")
alternative <- analyze_abc(a_cut = 0.75, b_cut = 0.90)
alternative$classes
```

Expect 3 products in A, 3 in B and 9 in C. Explain why the revenue
contribution of the top three products remains unchanged.
