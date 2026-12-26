# UC06 · Inventory Analysis

Which products need replenishment, and where is capital tied up in idle
stock? Reconstruct 30 daily stock balances, compare stock with reorder
points, and review inventory turnover at cost.

## Run

From a terminal at the repository root:

```sh
cd usecases/uc06_inventory_analysis
Rscript --vanilla run.R
Rscript --vanilla tests/test.R
```

Use R 4.1 or newer. The [runner](run.R), [analysis](scripts/analysis.R)
and [tests](tests/test.R) use the standard R distribution. With knitr,
rmarkdown and Pandoc available, generate the report in the same folder:

```sh
Rscript --vanilla run.R --report
```

Alternatively, open [report.Rmd](report.Rmd) in RStudio and click **Knit**.
The Knit button places the report beside the document. The command above
writes it under `output/`. Both use the source files directly.

## Inputs

- [Product master](data/products.csv) contains 15 synthetic products.
  Each unique `product_id` has a name, ABC class, fixed cost per unit in
  yen, fixed lead time in calendar days, and opening units on June 1.
  ABC classes follow the UC05 sample ranking. The labels are stored locally.
  UC06 uses separate demand data and runs independently.
- [Daily movements](data/sample.csv) contains one record per product per
  day from June 1 through June 30, 2025. Columns are `date` (YYYY-MM-DD),
  `product_id`, `received` and `sold`. Include zero-activity days explicitly.

Both files use UTF-8. Numeric fields contain one to seven digits. Lead time
and unit cost must be positive. Duplicate keys, unknown products, missing
days, negative closing balances or malformed inputs stop the analysis
before export. Previous results may still be on disk after a failed run.

## Calculate inventory performance

1. Add receipts to opening units and subtract sales to obtain closing units.
   Carry the balance forward to the next day.
2. Average each day's opening and closing balances. Average these daily
   midpoints over the period and multiply by unit cost.
3. Divide cost of goods sold (COGS) by average inventory at cost to obtain
   period turnover. Use total COGS and total average inventory for the
   portfolio. The result covers 30 days and is not annualized.
4. Inventory days = period days × average inventory value / COGS.
   Forward cover = closing units / mean daily sales. The first measure
   describes the period and the second uses the last available balance.
   Undefined ratios appear as blank CSV cells or N/A in the report.

## Review replenishment

The teaching model treats daily sales as independent observations of demand
and assumes fixed lead time, no open purchase orders and no backorders.

- Safety units = ceiling(1.645 × sample standard deviation of daily sales
  × square root of lead days).
- Reorder point = ceiling(mean daily sales × lead days) + safety units.

The multiplier is an illustrative setting. Demand spikes, supplier delays
and lost sales during stockouts can make these estimates unreliable.
A reorder point signals when to review stock. It does not specify how
many units to buy.

| Status | Rule | Sample products |
|---|---|---:|
| Stockout | Sales during the period and zero closing units | 1 |
| Reorder | Sales and positive closing units at or below the reorder point | 5 |
| Covered | Sales and closing units above the point | 6 |
| Idle | Stock remains with no sales in the period | 2 |
| No activity | No sales and zero closing units | 1 |

Idle is a screening rule. A 30-day window alone cannot establish age or
obsolescence. Review receipt dates and seasonality before taking action.

## Verify the outputs

| Generated file | Expected result |
|---|---|
| `output/summary.csv` | Closing stock JPY 543,900, COGS JPY 2,881,550, average inventory JPY 1,503,185, 1.92 turns and 15.65 days |
| `output/inventory.csv` | 15 products with flow balances, costs, demand, thresholds and status |
| `output/actions.csv` | 8 items ordered by status, ABC class and days of cover |
| `output/report.html` | Optional replenishment chart and inventory review |

The two idle products account for JPY 13,800. For the keyboard, average
sales of five units per day over a three-day lead time imply 15 units of
expected demand. Add three safety units for a reorder point of 18.
Closing stock is 12 units, or 2.4 days of cover.

Each run replaces the three CSVs. Include `--report` to refresh the HTML.
Tests use temporary fixtures to check the calculations, malformed inputs,
stock reconciliation, repeatability and CSV round trips.

## Practice

In an R console at the case root, compare the default buffer with zero:

```r
source("scripts/analysis.R")
standard <- analyze_inventory()
lean <- analyze_inventory(z = 0)
table(standard$inventory$status, lean$inventory$status)
```

Which products change status? Explain why the buffer changes the reorder
decision without changing the physical stock or historical turnover.
