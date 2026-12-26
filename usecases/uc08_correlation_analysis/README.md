# UC08 · Correlation Analysis

## Run the exercise

From a terminal at the repository root:

```sh
cd usecases/uc08_correlation_analysis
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

## Compare traffic and orders

Each synthetic store supplies one row for the same period. Use a unique
`store_id` and non-negative integer `visitors` and `orders`. The exercise
requires at least five stores and variation in both measurements.

1. Plot visitors against orders and inspect the pattern.
2. Compute Pearson's r on the original values for linear association.
3. Compute Spearman's rho on ranks for monotonic association. Ties receive
   average ranks.
4. Omit one store at a time and rank the results by the absolute change
   in Pearson's r. Change means the new coefficient minus the full one.

## Expected results and practice

- `output/summary.csv` shows 20 stores, Pearson r = 0.3684 and Spearman
  rho = 0.6992 for the full sample.
- `output/sensitivity.csv` gives one row per omitted store. Without S120,
  Pearson r rises to 0.9815. A constant variable after omission makes the
  coefficients undefined and leaves their CSV fields blank.

Tests cover perfect negative association, tied ranks and constant inputs.
The full sample remains the primary result. A larger correlation after
omission does not justify excluding a store. Traffic and orders may both
depend on store size or opening hours.

Inspect S120 in the CSV. Could an event or a counter error explain the
difference? Identify evidence you would request before correcting it.
