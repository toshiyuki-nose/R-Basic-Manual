# UC10 · Sales Forecasting

## Run the example

From a terminal at the repository root:

```sh
cd usecases/uc10_sales_forecasting
Rscript --vanilla run.R
Rscript --vanilla tests/test.R
```

Use R 4.1 or newer. The [runner](run.R), [analysis](scripts/analysis.R)
and [tests](tests/test.R) use the standard R distribution. For
`output/report.html`, use knitr, rmarkdown and Pandoc in the same folder:

```sh
Rscript --vanilla run.R --report
```

Alternatively, knit [report.Rmd](report.Rmd) in RStudio to save HTML
beside the document. Both methods read the [synthetic sample](data/sample.csv)
directly. Keep the UTF-8 headers and supply unformatted numeric values
up to one billion. Missing values stop the analysis before export.
Each successful run replaces the CSVs. Include `--report` to refresh HTML.
Earlier results may remain on disk after a failed run.

## Forecast monthly sales

Use one row per month with a unique `month` (YYYY-MM) and non-negative
whole-yen `sales_jpy`. Provide at least 36 consecutive months. The sample
covers January 2022 through December 2025. A missing month is an error.
Record a real zero-sales month explicitly.

1. Sort by calendar month and keep the last 12 months out of training.
2. Predict all 12 months from one cutoff. The seasonal naive benchmark
   copies the same month one year earlier. The regression fits a straight
   time trend plus month-of-year effects with `lm()`.
3. Compare mean absolute error (MAE) and root mean squared error (RMSE)
   in yen. RMSE gives large misses more weight.
4. Refit the regression on all observations and project the next six
   months. The exercise always projects this model regardless of its score.

## Check the results

| Output | Expected result |
|---|---|
| `output/summary.csv` | MAE of JPY 47,083 for the benchmark and JPY 5,472 for the regression |
| `output/backtest.csv` | 12 months of actuals, both predictions and regression prediction limits |
| `output/future.csv` | January through June 2026, starting near JPY 484,146 |

The data were constructed with additive monthly effects and a steady
trend. This favors the regression. Its individual 95% prediction intervals
assume a stable relationship with independent, approximately normal errors
of constant variance. They do not provide simultaneous coverage for all
six months. The model can produce negative forecasts on other datasets.

## Practice

Which held-out months fall outside the prediction interval? Look at the
errors in time order. For additional validation, repeat the analysis with
earlier cutoffs. The tests change all holdout outcomes and confirm that
the original holdout predictions remain fixed.
