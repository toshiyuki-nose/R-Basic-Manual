# UC19 · Market Basket Analysis

## Run the exercise

From a terminal at the repository root:

```sh
cd usecases/uc19_market_basket_analysis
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

## Find product pairs in a shopping basket

Use one row per unique basket and item. A basket containing one product
still contributes to the denominator. The 24 synthetic baskets contain
five products. Quantities and transaction sequence are outside this model.

This small example enumerates every directed pair of distinct items using
the cross-product of a binary basket-by-item table. It does not search
for rules with multiple antecedents. For X followed by an arrow to Y:

- Support = baskets containing both / all baskets.
- Confidence = baskets containing both / baskets containing X.
- Lift = confidence / the fraction of all baskets containing Y.

Keep pairs with support at least 0.15 and confidence at least 0.50.
Thresholds use unrounded values. The matrix needs space proportional to
the square of the number of items, so use a small catalog.

## Results and practice

- `output/summary.csv` shows seven directed rules passing both thresholds.
- `output/rules.csv` ranks rules by lift and confidence. Pasta and Sauce
  co-occur in six baskets, giving 25% support and lift of about 1.778.

Compare Milk to Coffee with Coffee to Milk. The same seven baskets
produce different confidence values (70% versus about 63.6%). Try
`analyze(min_support = 0.25, min_confidence = 2/3)` in R after sourcing
the analysis. A high lift alone does not show that bundling increases sales.
