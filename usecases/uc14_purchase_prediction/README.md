# UC14 · Purchase Prediction

## Run the example

From a terminal at the repository root:

```sh
cd usecases/uc14_purchase_prediction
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

## Estimate the probability of a purchase

Each row contains a customer ID, split, visits over the past 30 days,
items in the cart, days since the latest visit, and a binary `purchased`
outcome. One means at least one purchase within the next 30 days.
Fit a logistic model on the three numeric predictors using `glm()` with
a binomial family. Convert log odds to probabilities with response prediction.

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

## Expected results

| Output | Check |
|---|---|
| `output/summary.csv` | Logistic AUC 0.705 and Brier score 0.191 versus the baseline's 0.500 and 0.212 |
| `output/coefficients.csv` | One additional cart item multiplies fitted odds by about 1.87, holding the other predictors fixed. |
| `output/thresholds.csv` | At 0.50, flag 12 buyers and 13 nonbuyers. Miss 24 buyers. |
| `output/predictions.csv` | Actual label and scores for 120 held-out customers |

## Practice

At 0.50 the logistic model gets 69.17% correct. The baseline gets 70%
by labeling everyone a nonbuyer. Compare the two models' recall and Brier
scores. Why might accuracy alone be a poor guide? Then compare the
workload at cutoffs 0.30 and 0.70. These are descriptive comparisons.
Purchasing propensity alone cannot estimate the effect of sending an offer.
