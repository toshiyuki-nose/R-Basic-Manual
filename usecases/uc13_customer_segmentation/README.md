# UC13 · Customer Segmentation

## Run the example

From a terminal at the repository root:

```sh
cd usecases/uc13_customer_segmentation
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

## Compare distance-based clusters with RFM rules

The local CSV contains the 15 synthetic UC04 customer profiles as of
2025-06-30. It includes customer ID, days since the last purchase, purchase
count, total spend in yen, and the UC04 rule-based segment. UC04 does
not need to run first.

1. Use only recency, frequency and spend. Subtract each column mean and
   divide by its sample standard deviation so yen amounts do not dominate.
2. Fit K-means for k = 2 through 5 with seed 13 and 50 starts per k.
   Compare within-cluster sums of squares. More groups tend to reduce this
   quantity even when extra groups have little practical value.
3. Use three clusters for interpretation. Relabel them by increasing mean
   days since purchase. These labels do not rank customer value.
4. Compare the clusters with the earlier rules after fitting. Neither
   grouping supplies ground truth for the other.

Require unique customer IDs, positive order counts and spend, at least
six distinct numeric profiles and variation in all three measurements.

## Expected results

| Output | Check |
|---|---|
| `output/summary.csv` | K1, K2 and K3 contain 7, 4 and 4 customers. Means use the original units. |
| `output/assignments.csv` | All 15 customers with their prior segment and assigned cluster |
| `output/comparison.csv` | All three Champions in K1. The two At risk customers split between K1 and K3. |
| `output/diagnostics.csv` | Three groups account for 67.71% of total standardized variation. |

## Practice

Compare C112 and C113 in the assignments. Both crossed the UC04 risk
threshold. Which measurements explain why they need not be close together?
Try changing only the prior segment labels. The tests confirm that these
labels cannot affect the fitted clusters.
