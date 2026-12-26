# UC11 · Monte Carlo Simulation

## Run the example

From a terminal at the repository root:

```sh
cd usecases/uc11_monte_carlo_simulation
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

## Compare inventory policies

The input contains unique non-negative integer demand levels and positive
integer weights. Each probability equals its weight divided by the total.
This is a hypothetical single selling period. Unfilled demand is lost.

Compare stocking 70, 100 and 130 units under the same 10,000 demand draws
(seed 42). For each draw, sell the smaller of demand and stock. In yen:

```text
profit = 1500 × sold + 300 × unsold − 900 × stocked − 25000
```

The assumptions are fixed selling price, salvage value, unit cost and
overhead. A shortage occurs when demand exceeds stock. A loss occurs
when profit is strictly negative.

## Check the results

- `output/summary.csv` compares mean profit, Monte Carlo standard error,
  loss and shortage percentages, and empirical profit percentiles.
  The exact expected profits are JPY 13,400, 20,600 and 13,400 respectively.
  The simulated mean for 100 units is JPY 20,351.60.
- `output/distribution.csv` lists probabilities, observed frequencies
  and profit under each policy. Multiply each profit column by the
  probabilities and sum to verify the exact expected profit.

A 70-unit policy has a lower theoretical loss probability (10%) than
100 units (30%). The larger policy reduces unmet demand. Define the
objective before choosing between them. These figures describe the
assumed demand distribution, not an observed business.

## Practice

From an R console in this folder, compare two simulation sizes:

```r
source("scripts/analysis.R")
analyze(trials = 1000, seed = 7)$summary
analyze(trials = 100000, seed = 7)$summary
```

Monte Carlo standard error is the sample standard deviation of profit
divided by the square root of the trial count. It usually falls as the
simulation grows. Individual-period uncertainty remains. Tests cover
reproducibility, seed restoration and deterministic demand.
