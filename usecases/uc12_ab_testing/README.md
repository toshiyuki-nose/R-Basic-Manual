# UC12 · A/B Testing

## Run the example

From a terminal at the repository root:

```sh
cd usecases/uc12_ab_testing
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

## Compare conversion rates

Supply exactly one row for each `variant` (A control and B treatment).
Use whole counts for `users` and `conversions`. Assume random assignment,
one independent outcome per user, disjoint groups, identical follow-up
windows and a sample size chosen before looking at the results.
Aggregate counts cannot establish that these assumptions hold.

The primary hypothesis is equal conversion probabilities versus a
two-sided difference at alpha 0.05. Use `prop.test()` without continuity
correction. The test uses a pooled null proportion. The approximate 95%
confidence interval for B minus A uses separate sample proportions.
Require at least ten conversions and ten non-conversions in each arm as
a teaching safeguard for the approximation.

## Check the results

- `output/variants.csv` shows 500 conversions out of 5,000 users for A
  (10.0%) and 580 out of 5,000 for B (11.6%).
- `output/summary.csv` reports an absolute increase of 1.60 percentage
  points, a relative lift of 16%, a 95% interval of approximately 0.38
  to 2.82 percentage points, and a two-sided p-value near 0.00995.

Subtract the rates to get percentage points. Divide that difference by
the control rate to get relative lift. The p-value is calculated under
equal probabilities. It is not the probability that B is worse.

## Practice

If rollout costs require an improvement above one percentage point, does
the interval clear that threshold? A result can be statistically significant
while there is still uncertainty about practical value. Do not repeatedly
check a fixed-horizon test to choose when to stop. Tests verify the pooled
calculation, reversed labels, equal rates and invalid counts.
