# UC07 · Hypothesis Testing

## Run the exercise

From a terminal at the repository root:

```sh
cd usecases/uc07_hypothesis_testing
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

## Compare two mean delivery times

Each synthetic shipment has a unique `shipment_id`, a `route` (North or
South) and positive `hours`. Supply at least two observations per group
with some within-group variation.

Use a two-sided Welch t-test at alpha 0.05. The null hypothesis is a zero
population mean difference (South minus North). The alternative is a
nonzero difference. Welch's method allows unequal group variances. It
assumes independent shipments. With small samples, inspect the plot for
strong skew or extreme values. Repeated trips by one driver may violate
independence.

Divide the observed difference by its standard error to obtain the test
statistic. The squared standard error is the sum of each sample variance
divided by its group size. R's `t.test()` computes the degrees of freedom
and confidence interval.

## Expected results and practice

- `output/routes.csv` shows 16 North shipments averaging 44.50 hours and
  14 South shipments averaging 39.21 hours.
- `output/summary.csv` gives a difference of −5.29 hours, a 95% confidence
  interval from −8.31 to −2.26 hours and p ≈ 0.00140. Reject equal means
  under the stated assumptions. Distance and shipment mix could also
  explain the observed difference.

Tests reverse the comparison and check the equal-means case. Failure to
reject does not establish equivalence.

Suppose a change must save at least four hours. The sample estimate exceeds
that target. Does the entire interval support that claim? Check the
endpoint closest to zero.
