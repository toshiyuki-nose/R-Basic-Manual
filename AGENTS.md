# Working on R-Basic-Manual

These instructions apply throughout this repository. The owner reviews changes
and makes final decisions. ChatGPT plans and reviews the work. Codex implements,
tests, and reports the results.

## Before editing

- Confirm the repository root with `git rev-parse --show-toplevel` and record
  `git status --short`. Check for more specific instructions in the target folder.
- Identify the requested task and its acceptance criteria. Keep unrelated
  changes intact, including untracked files and work from previous tasks.
- Proceed with safe, reversible work. Report permission errors, conflicts, and
  potential effects on other resources. If access is limited, continue any
  independent checks and distinguish verified findings from assumptions.
- Keep teaching materials, code comments, and learner-facing messages in
  English. Give progress updates and completion reports in Japanese.

## Chapters 01–24

Preserve all 24 chapters and their numbering. Use the [README](README.md)
as the learner's entry point. Keep chapter titles, links, dependencies, and
instructions consistent with the actual files.

| Material | Convention |
|---|---|
| Companion scripts | Run `scripts/NN_topic.R` from the repository root. |
| Tutorials | Knit `docs/NN_topic.Rmd` with the document folder as the working directory. |
| Sample inputs | Use `data/` in scripts and `../data/` in tutorial chunks. |
| Generated results | Use `output/` in scripts and `../output/` in tutorial chunks. Create the directory when needed. |
| Shiny apps | Keep chapter apps in `apps/`. Launch Chapter 22 from the root with `shiny::runApp("apps/shiny_sales_22")`. |

- Use two-digit chapter numbers and matching lowercase, underscore-separated
  file stems. Avoid leading or trailing spaces and machine-specific paths.
- When changing an example, check its companion file, narrative, diagrams,
  and README references. Keep output names identical across both versions.
  Follow Chapter 19's naming pattern for chapter exports, e.g. `analysis_result_19.csv`.
- Use readable, beginner-friendly R. Make dependencies explicit. Keep package
  installation instructions separate from executable examples and use
  `eval=FALSE` for installation chunks.

## Independent use cases

- Place each new practical project in its own directory under `usecases/`.
  Keep its instructions, code, inputs, generated results, and tests together.
  Do not renumber the manual or use its output directory for a use case.
- Document the objective, dependencies, working directory, run steps, expected
  results, and verification steps. Each case should run without executing a
  different case or loading a saved R workspace.
- Use synthetic or redistributable sample data. Keep credentials, private
  datasets, and local configuration out of tracked files.
- Start from [the use case guide](usecases/README.md) and copy the files in
  `usecases/_template/` into `usecases/ucNN_short_name/`. Run each case from
  its own root. Keep generated files under its own `output/`.

## Protect data and the environment

- Work within this project. Leave other repositories, shared R libraries,
  startup files, and persistent environment settings unchanged. Use an
  isolated temporary workspace for tests that write files or modify data.
- Preserve original inputs. For Chapter 20, check that the sample file exists
  before connecting, use `RSQLite::SQLITE_RO`, and register
  `on.exit(dbDisconnect(con), add = TRUE)` immediately after connecting inside
  a function. Bind variable values as query parameters.
- Keep generated reports, exports, R session files, and IDE state out of Git.
  Check `.gitignore` before introducing new output locations.

## Verify the change

Choose checks that exercise the changed behavior. Run R in a fresh session
without restoring `.RData`. Use a temporary copy when a test could replace
existing outputs. From the repository root, for example:

```sh
Rscript --vanilla -e "source('scripts/01_hello_r.R'); stopifnot(result == 30)"
Rscript --vanilla -e "stopifnot(rmarkdown::pandoc_available()); rmarkdown::render('docs/24_end_to_end_analysis.Rmd')"
```

| Change | What to verify |
|---|---|
| README or navigation | Check local links, chapter numbers, file names, and example commands. |
| Script or tutorial | Run the affected script and render its companion tutorial. Compare key results. Report Markdown-only checks separately if HTML rendering is unavailable. |
| File import or export | Check paths, names, dimensions, and values after reading the output back. |
| SQLite | Test normal queries, missing input, rejected writes, and cleanup after an SQL error using disposable copies. |
| Shiny | Check startup and shutdown. Exercise any changed controls and outputs. |
| Use case | Follow its documented steps from a clean start and check expected outputs and relevant failure cases. |

## Review and handoff

- Review the diff and new files. Run `git diff --check` and compare
  `git status --short` with the initial state. Inspect untracked files
  separately because they are absent from the default diff.
- Do not commit or push without explicit owner approval for that action.
  Preserve the owner's staging choices. Never discard unrelated changes.
- Report the task ID, changed files, test results, skipped checks, warnings,
  and Git state in Japanese. Flag outstanding decisions for the owner.
