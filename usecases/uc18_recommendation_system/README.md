# UC18 · Recommendation System

## Run the exercise

From a terminal at the repository root:

```sh
cd usecases/uc18_recommendation_system
Rscript --vanilla run.R
Rscript --vanilla tests/test.R
```

Use R 4.1 or newer and the standard R distribution.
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

## Recommend products from purchase history

Use one row per unique customer and item. The phase is either history
or next. All histories precede the common cutoff. Each customer has one
later, previously unseen item for evaluation. The synthetic data has 36
customers with three historical items each. Use at least three unseen
catalog items per customer. The model does not handle new customers.

Build a binary customer-by-item table from history only. Cosine similarity
equals the number of shared buyers divided by the geometric mean of the
two buyer counts. Sum these similarities over the customer's owned items
and rank unseen products. Break ties by popularity and then item name.
The baseline ranks by buyer count and item name. Unknown future products
cannot be recommended.

## Results and practice

- `output/summary.csv` reports 31 hits out of 36 for item similarity and
  6 for popularity. Hit rate checks membership in the top three. Mean
  reciprocal rank gives 1, 1/2, 1/3 or 0 for ranks one to three or a miss.
- `output/recommendations.csv` shows each rank, similarity score, popularity
  alternative and held-out purchase. Scores are not probabilities.

Inspect U101. Why might a customer buy across product families? The sample
has intentionally strong groups and optimistic hit rates. Tests replace
the future choices and verify that the ranking remains unchanged.
