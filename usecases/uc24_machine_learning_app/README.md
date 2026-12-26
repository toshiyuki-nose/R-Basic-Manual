# UC24 · Machine Learning App

## Run the batch example

Use R 4.1 or newer with the packages listed below. From a terminal at the
repository root:

```sh
cd usecases/uc24_machine_learning_app
Rscript --vanilla run.R
Rscript --vanilla tests/test.R
```

The [runner](run.R) and [tests](tests/test.R) use the same
[analysis functions](scripts/analysis.R). For HTML, use knitr, rmarkdown
and Pandoc in the case folder:

```sh
Rscript --vanilla run.R --report
```

The command generates `output/report.html`. Knitting [report.Rmd](report.Rmd)
directly in RStudio saves HTML beside the document. Runs replace their CSVs.
Use `--report` to refresh HTML too. Earlier outputs may remain after failure.

## Explore a purchase model in Shiny

Install shiny if missing. From the repository root in the R console:

```r
shiny::runApp("usecases/uc24_machine_learning_app")
```

The [sample](data/sample.csv) is an independent copy of UC14. It contains
600 synthetic customers with unique IDs, a fixed split, visits over 30 days,
cart size, days since the last visit and a binary purchase outcome during
the following 30 days. The app fits logistic regression once using 480
training rows and evaluates on the other 120. It does not save user input.

1. Start with five visits, two items and seven days. The fitted probability
   is 46.1%. At 0.50 this customer falls below the cutoff.
2. Move the threshold to 0.30. The decision changes while the probability
   stays fixed. The number flagged in the holdout rises from 25 to 59.
3. Add one cart item. The probability increases to 61.5% in this scenario.
   Stop the app using Stop in RStudio.

[app.R](app.R) and the static report share the same model code. The CSVs
contain threshold metrics and cart-size scenarios. The report is a static
preview. These descriptive scenarios cannot measure the effect of an offer.
The tests verify both the live reactive logic and isolation of test labels.
