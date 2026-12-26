# Template example · Support tickets by channel

## Objective

Which support channel received the most tickets? A support lead can use this
summary to decide where to investigate demand. Ticket volume does not measure
handling time.

## Input

[Sample data](data/sample.csv) contains six synthetic batches. Each row is a
separate batch, so repeated channels contribute to the same total.

| Column | Meaning | Rule |
|---|---|---|
| `channel` | Support channel | Trim outer spaces. Reject missing or blank labels. |
| `tickets` | Tickets in the batch | Require a non-negative whole number written in decimal digits. |

The analysis stops on invalid input before replacing the previous CSV.
After a failed run, any existing CSV belongs to an earlier run.

## Run

Use the folder containing this README as the working directory. For the
original template, start in the repository root and run
`cd usecases/_template` in your terminal. The script and tests use base R
only. Use a recent version of R (4.1 or newer).

```sh
Rscript --vanilla run.R
Rscript --vanilla tests/test.R
```

[run.R](run.R) calls the [analysis functions](scripts/analysis.R) and
creates or replaces `output/summary.csv`. The [tests](tests/test.R) use
temporary files and print `PASS` on success.

## Expected results

The CSV contains 42 tickets in total. Sort by descending volume and break
ties alphabetically by channel.

| channel | tickets |
|---|---:|
| Email | 18 |
| Chat | 15 |
| Phone | 9 |

## Optional HTML report

The [report](report.Rmd) uses the same functions and reads the sample
directly. It requires `rmarkdown`, `knitr`, and Pandoc. From an R console
in the case folder, run:

```r
stopifnot(rmarkdown::pandoc_available())
dir.create("output", showWarnings = FALSE)
rmarkdown::render("report.Rmd", output_dir = "output")
```

Open `output/report.html` and check that Email leads with 18 tickets.
Regenerate both outputs after changing the input.
