# UC16 · Sales Prediction

## Run the exercise

From a terminal at the repository root:

```sh
cd usecases/uc16_sales_prediction
# Once on a fresh checkout if XGBoost is missing:
Rscript --vanilla scripts/setup.R
Rscript --vanilla run.R
Rscript --vanilla tests/test.R
```

Use R 4.4 or newer and XGBoost 3.x. The [setup script](scripts/setup.R)
installs missing runtime packages into the ignored `local-library/`
folder for this case only. The tested environment used R 4.4.3 and XGBoost
3.2.1.1. A compatible CRAN package and internet access are needed for setup.
The [runner](run.R) and [tests](tests/test.R) share the [analysis](scripts/analysis.R).
With knitr, rmarkdown and Pandoc available, generate `output/report.html`:

```sh
Rscript --vanilla run.R --report
```

Alternatively, knit [report.Rmd](report.Rmd) in RStudio to save HTML beside
the document. Both methods read the [synthetic sample](data/sample.csv)
directly. Keep the UTF-8 headers. Missing values and duplicate keys stop
processing before export. Runs replace the CSVs. Use `--report` to refresh
HTML. Earlier outputs may remain after a failed run.

## Predict daily sales from planned activity

Each of the 180 synthetic days supplies a unique ISO date, planned ad
spend in yen, a promotion flag (0 or 1) and realized sales in yen. Use
consecutive dates and non-negative integers of up to nine digits.
At least 90 days are required. The weekend flag comes from the date.

The first 150 days train a squared-error XGBoost model. Reserve the last
30 days for a single evaluation. The baseline is the training mean.
Use 60 boosting rounds, depth 3 and a learning rate of 0.10. Each round
adds a tree to improve the current estimates. The example assumes that
ad budgets and promotions are known before the prediction date.

## Results and practice

- `output/summary.csv` compares mean absolute error and root mean squared
  error in yen. Expected MAE is about 18,917 for the baseline and 3,777
  for XGBoost with version 3.2.1.1. Results may vary by version.
- `output/predictions.csv` lists actuals and both estimates for every test day.

Find the largest errors and check whether weekend promotions are involved.
UC10 models calendar effects. This separate exercise uses planned features
with nonlinear interactions. Different datasets prevent a direct comparison
of their error magnitudes. Tests change held-out sales and verify that
predictions remain fixed.
