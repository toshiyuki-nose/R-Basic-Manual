# UC15 · Customer Churn Prediction

## Run the example

From a terminal at the repository root:

```sh
cd usecases/uc15_churn_prediction
Rscript --vanilla run.R
Rscript --vanilla tests/test.R
```

Use R 4.1 or newer. The [runner](run.R), [analysis](scripts/analysis.R)
and [tests](tests/test.R) use the standard R distribution. For
`output/report.html`, use knitr, rmarkdown and Pandoc in the same folder:

```sh
Rscript --vanilla run.R --report
```

Alternatively, knit [report.Rmd](report.Rmd) in RStudio to save HTML beside
the document. Both methods read the [synthetic sample](data/sample.csv)
directly. Keep its UTF-8 headers. Numeric fields use non-negative whole
numbers up to one billion. Missing values stop the run before export.
Runs replace the CSVs. Include `--report` to refresh HTML. Earlier
outputs may remain after failed validation.

## Compare a decision tree and a random forest

Each row contains a customer ID, split, days inactive, support tickets
and sessions in the previous 30 days, tenure in months, and a binary
`churned` outcome. One means cancellation within the next 30 days.

The fixed split uses 480 customers for training and 120 for evaluation.
A unique customer appears only once. Predictors are observed at the cutoff.
The target is recorded over the following 30 days. Never use future outcomes
as features. The optional [generator](scripts/generate_sample.R) shows the
synthetic data assumptions. Running it replaces the sample, so use a fresh
R session in a disposable copy for experiments.

The baseline assigns everyone the training event rate. At a threshold of
0.50, a score at or above the threshold is positive. Precision is the
fraction of flagged customers with the event. Recall is the fraction of
actual events detected. F1 is their harmonic mean. Undefined ratios are
blank in CSV. AUC compares the ranking of positives and negatives with
half credit for ties. Lower Brier scores indicate smaller squared errors
in predicted probabilities.

The tests change held-out labels without changing the predictions. Use
a separate validation sample for tuning. The synthetic holdout cannot
establish performance on real customers.

## Inspect the algorithm

This teaching implementation uses standard R. The single binary tree
considers all four predictors at each node. It checks midpoints between
distinct values, selecting the largest reduction in weighted Gini impurity.
A node stops at depth six, with fewer than 16 observations, with a pure
outcome, or if no useful split leaves at least eight observations per child.

The forest trains 101 trees using seed 15. Each tree draws 480 training rows
with replacement. Each node samples two different predictors. Trees use
the same depth and leaf limits as the single tree. Average the positive
fractions in the reached leaves to score a customer. This small implementation
does not tune hyperparameters or assess probability calibration.

## Expected results and practice

- `output/summary.csv` compares the baseline, tree and forest. AUC rises
  from 0.791 for the tree to 0.863 for the forest.
- `output/predictions.csv` contains labels, scores and forest decisions for
  all 120 test customers.

At 0.50 the tree flags 23 churners and 7 false alarms. The forest flags
22 churners and 5 false alarms. Which trade-off would you prefer if missing
one churner cost five times as much as a false alarm? Compare the resulting
costs without assuming that a high risk score guarantees successful retention.
