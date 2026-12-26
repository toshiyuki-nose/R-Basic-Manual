# Practical R use cases

Each case is a self-contained project. Start with the [working example](_template/README.md)
to see how the analysis, report, and tests fit together.

## Available cases

| ID | Case | Skills |
|---|---|---|
| UC01 | [Data Quality Validation](uc01_data_quality_validation/README.md) | Check order data, investigate findings, and generate a quality report. |
| UC02 | [Sales KPI Analysis](uc02_sales_kpi_analysis/README.md) | Compare monthly sales, order volume, average order value, and sales mix. |
| UC03 | [ETL Pipeline](uc03_etl_pipeline/README.md) | Standardize CSV and Excel orders, quarantine invalid rows, and verify transactional SQLite loads. |
| UC04 | [Customer Analysis](uc04_customer_analysis/README.md) | Score purchase recency, frequency and monetary value, then compare customer segments. |
| UC05 | [ABC and Pareto Analysis](uc05_abc_analysis/README.md) | Rank products by revenue, measure concentration and compare ABC classes. |
| UC06 | [Inventory Analysis](uc06_inventory_analysis/README.md) | Reconstruct stock balances, calculate turnover and prioritize replenishment. |
| UC07 | [Hypothesis Testing](uc07_hypothesis_testing/README.md) | Compare mean delivery times with a Welch t-test and a confidence interval. |
| UC08 | [Correlation Analysis](uc08_correlation_analysis/README.md) | Compare Pearson and Spearman correlations and investigate influential stores. |
| UC09 | [Regression Analysis](uc09_regression_analysis/README.md) | Compare three predictions on held-out stores and inspect residuals. |
| UC10 | [Sales Forecasting](uc10_sales_forecasting/README.md) | Backtest monthly forecasts and interpret prediction intervals. |
| UC11 | [Monte Carlo Simulation](uc11_monte_carlo_simulation/README.md) | Compare inventory policies under uncertain demand and verify simulated profits. |
| UC12 | [A/B Testing](uc12_ab_testing/README.md) | Compare conversion rates, confidence intervals and practical thresholds. |
| UC13 | [Customer Segmentation](uc13_customer_segmentation/README.md) | Compare standardized K-means clusters with UC04 rules. |
| UC14 | [Purchase Prediction](uc14_purchase_prediction/README.md) | Estimate purchase probabilities and compare decision thresholds. |
| UC15 | [Customer Churn Prediction](uc15_churn_prediction/README.md) | Compare a single decision tree and a random forest on held-out customers. |
| UC16 | [Sales Prediction](uc16_sales_prediction/README.md) | Compare XGBoost with a training mean on later dates. |
| UC17 | [Anomaly Detection](uc17_anomaly_detection/README.md) | Flag unusual daily orders using a trailing median and MAD. |
| UC18 | [Recommendation System](uc18_recommendation_system/README.md) | Evaluate item similarity against a popularity baseline. |
| UC19 | [Market Basket Analysis](uc19_market_basket_analysis/README.md) | Compare support, confidence and lift for product pairs. |
| UC20 | [Text Mining](uc20_text_mining/README.md) | Rank English support terms by frequency and TF-IDF. |
| UC21 | [Interactive Dashboard](uc21_interactive_dashboard/README.md) | How do sales change by region and product category? |
| UC22 | [Automated Reporting](uc22_automated_reporting/README.md) | How can one template generate a report for every region? |
| UC23 | [REST API Integration](uc23_rest_api_integration/README.md) | How can we check an API response before exporting task counts? |
| UC24 | [Machine Learning App](uc24_machine_learning_app/README.md) | How does a decision threshold affect missed purchases and false alarms? |
| UC25 | [End-to-End Analytics](uc25_end_to_end_analytics/README.md) | How can daily sales records become a validated seven-day forecast? |

## Check all cases

Run [the case checker](check_cases.R) from the repository root. It runs each
case in a separate temporary folder and fresh R session. It leaves existing
reports, exports and databases untouched. Install the dependencies listed in
the case READMEs before running the checks. For UC16, follow the
[local XGBoost setup](uc16_sales_prediction/README.md). The checker copies
the local library into the temporary case folder when present.

```sh
Rscript --vanilla usecases/check_cases.R
Rscript --vanilla usecases/check_cases.R --reports
```

The first command runs the tests. The second also runs each pipeline and
checks for a nonempty HTML report. Both report the number of successful
cases and return a nonzero exit code if any case fails.

## Create a case

Use `ucNN_short_name` with a two-digit ID and lowercase words separated by
underscores. For example, UC01 uses `uc01_data_quality_validation`.

Run this code in R from the repository root. Change the destination first.
It copies only the starter files and refuses to overwrite an existing case.

```r
target <- "usecases/ucNN_short_name"
starter <- "usecases/_template"
files <- c("README.md", "run.R", "report.Rmd", "data/sample.csv",
           "scripts/analysis.R", "tests/test.R")
stopifnot(all(file.exists(file.path(starter, files))), !file.exists(target))
stopifnot(dir.create(target))
for (folder in c("data", "scripts", "tests")) {
  stopifnot(dir.create(file.path(target, folder)))
}
stopifnot(file.copy(file.path(starter, files), file.path(target, files)))
```

Open the new folder as your working directory. Follow its README to verify
the unchanged example before adapting it.

## Design the analysis

1. Define the question, intended reader, and decision the results support.
2. Document each input column, units, missing-value rules, and data source.
   Include a small synthetic or redistributable example under `data/`.
3. Put reusable R functions in `scripts/`. Validate the input before writing.
   Use `run.R` to call the functions and create exports under the case's `output/`.
4. Use `report.Rmd` to explain the results, assumptions, and limitations.
   Share functions with the script so the report can run from a clean start.
5. Replace the starter assertions in `tests/test.R` with independent expected
   values and realistic failure cases. Keep test writes in a temporary folder.
6. Update the case README with dependencies, commands, expected files and
   values, and how to interpret them. Link the finished case from this page.

## Review before handoff

- Run the case and its tests in fresh R sessions. Check repeat runs, invalid
  inputs, and the contents of each export after reading it back.
- Render the report and compare the key figures with the exported data.
- Keep the case independent of the chapter folders and other use cases.
  Avoid absolute paths, saved workspaces, automatic installs, and credentials.
- Check Git status for generated artifacts. Keep original sample data intact.
