# UC09 · Regression Analysis

## Run the exercise

From a terminal at the repository root:

```sh
cd usecases/uc09_regression_analysis
Rscript --vanilla run.R
Rscript --vanilla tests/test.R
```

Use R 4.1 or newer. The [runner](run.R), [analysis](scripts/analysis.R)
and [tests](tests/test.R) use the standard R distribution. To generate
`output/report.html`, use knitr, rmarkdown and Pandoc in the same folder:

```sh
Rscript --vanilla run.R --report
```

Alternatively, knit [report.Rmd](report.Rmd) in RStudio to save HTML beside
the document. Both methods read [the sample CSV](data/sample.csv) directly.
Keep its UTF-8 headers and use unformatted numbers up to one billion.
Blank fields, literal NA and duplicate IDs stop analysis before export.
Runs replace the CSVs. Include `--report` to refresh the HTML too. Earlier
files may remain after a failed run.

## Estimate orders at held-out stores

The 30 synthetic stores are separate from UC08. Each row supplies a unique
`store_id`, a fixed `split` (train or test) and non-negative whole numbers
for `visitors`, `staff_hours` and `orders` over one period. Use at least
five training rows and one test row.

Fit three models on training rows only. Compare the training mean with
`orders ~ visitors` and `orders ~ visitors + staff_hours`. Evaluate all
three on the same test rows. MAE averages absolute errors. RMSE takes
the square root of mean squared error and gives large misses more weight.
Both measure errors in orders. Traffic and staffing must be available
when making a prediction.

Inspect residuals for curvature and uneven spread. Conventional intervals
assume a linear mean, independent errors with stable variance and normal
errors for exact small-sample inference. A linear model can predict
fractional or negative counts. The small holdout limits generalization.

## Expected results and practice

| File | What to verify |
|---|---|
| `output/summary.csv` | Holdout MAE of 9.83, 5.73 and 2.72 orders for the three models |
| `output/coefficients.csv` | Multiple regression coefficients and 95% confidence intervals |
| `output/predictions.csv` | Six held-out stores with actuals, predictions and 95% individual prediction intervals for multiple regression |
| `output/residuals.csv` | Fitted values and residuals for 24 training stores |

Tests change all test outcomes and verify that coefficients and predictions
remain fixed. They also check collinearity and invalid splits.

Find the largest absolute error for the multiple regression. Does a lower
MAE mean a smaller error for every store?
