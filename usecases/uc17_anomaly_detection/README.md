# UC17 · Anomaly Detection

## Run the exercise

From a terminal at the repository root:

```sh
cd usecases/uc17_anomaly_detection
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

## Detect order spikes and drops

Use consecutive YYYY-MM-DD dates and non-negative daily order counts
of up to nine digits. There are 90 synthetic days. The first 28 are
reserved for initialization. Each later day uses only the previous 28
daily counts, including any previous anomalies.

Compute the median and the median absolute deviation (MAD) multiplied
by 1.4826. Divide today's difference from the median by this scaled
MAD. A robust score with absolute value strictly above 3.5 triggers a
review. With zero spread, flag any departure from the median and leave
the score blank. This statistical detector has no labeled training step.

## Results and practice

- `output/summary.csv` shows 62 scored days, five spikes and one drop.
- `output/scores.csv` gives the rolling center, spread, score and flag.
- `output/alerts.csv` contains the six flagged days.

The three deliberate events are February 5 (185), February 20 (30) and
March 20 (205). Three ordinary observations also cross the default
threshold. Compare with `analyze(threshold = 5)$alerts` after sourcing
the analysis file. Raising the threshold retains only the three injected
events here. Validate on another series before adopting it. Daily patterns,
holidays and sustained shifts can make a rolling reference misleading.
