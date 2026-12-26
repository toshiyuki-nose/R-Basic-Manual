# UC20 · Text Mining

## Run the exercise

From a terminal at the repository root:

```sh
cd usecases/uc20_text_mining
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

## Extract keywords from English support tickets

Use unique ticket IDs, a supplied topic label and short English text.
The sample has 24 synthetic messages in Access, Billing and Delivery.
Do not use identifiable customer messages for this exercise.

1. Lowercase ASCII letters and split on nonletters. Discard one-letter
   tokens and the short stopword list in the source. Reject messages
   with no remaining terms.
2. Count occurrences and the number of distinct tickets containing a word.
3. Divide each word count by the number of retained tokens in that ticket.
   Multiply by the smoothed inverse document frequency,
   `1 + log((1 + tickets) / (1 + tickets_containing_term))`.
4. Average each term's TF-IDF across all tickets in a topic, including
   zero values. Keep up to five positive scores per topic.

## Results and practice

- `output/summary.csv` reports 24 tickets, 73 retained tokens and 30 terms.
- `output/frequencies.csv` lists corpus counts, document frequencies and IDF.
- `output/keywords.csv` ranks account, refund and parcel first for Access,
  Billing and Delivery respectively.

Compare a repeated word with a word found in many different tickets.
Try removing a word from the stopword list. Token frequency does not
establish sentiment. The ASCII tokenizer cannot segment Japanese text.
