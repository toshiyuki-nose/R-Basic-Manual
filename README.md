# R Basic Manual

A hands-on guide to learning **R programming** through the complete
**data analysis workflow**.

**From Hello R to End-to-End Data Analysis.**

This repository is designed for beginners who want to learn R step by
step through executable code, practical examples, visualization, data
manipulation, reporting, and complete analysis workflows.

------------------------------------------------------------------------

## Choose a learning path

This v1.0.0 release candidate contains **24 chapters and 25 independent
use cases**. Start with [Hello R](docs/01_hello_r.Rmd) or choose a project
from the [case index](usecases/README.md).

| Goal | Suggested route | What you will produce |
|---|---|---|
| Learn R | Chapters 01–14 | Scripts, summaries and plots |
| Prepare and analyze data | Chapters 15–24 | A retail analysis report |
| Understand business performance | UC01–06 | Data checks, KPIs and inventory decisions |
| Test assumptions and forecast | UC07–12 | Statistical comparisons and simulations |
| Explore machine learning | UC13–20 | Segments, predictions and recommendations |
| Deliver results | UC21–25 | Shiny apps, automated reports and a daily pipeline |

See the [release notes](RELEASE.md) for the tested environment, full
verification commands and known limitations.

# Overview

The goal of this repository is not simply to memorize R syntax or
individual functions.

Instead, the objective is to learn how R can be used throughout the data
analysis process.

``` text
Data
  ↓
Import
  ↓
Inspect
  ↓
Validate / Clean
  ↓
Transform
  ↓
Analyze
  ↓
Visualize
  ↓
Interpret
  ↓
Report
```

The manual begins with basic R syntax and gradually progresses toward
practical data analysis using packages such as `dplyr`, `tidyr`, and
`ggplot2`.

The final chapters introduce database connectivity, R Markdown, Shiny,
built-in datasets, and a complete End-to-End Analysis Project.

Each chapter pairs a script with a tutorial. Some chapters also include sample data or an app.

-   **R Script (.R)** --- executable sample code
-   **R Markdown (.Rmd)** --- explanations, examples, and hands-on
    instructions
-   **Sample Data** --- datasets used in exercises
-   **Applications** --- interactive examples such as Shiny

------------------------------------------------------------------------

# Learning Roadmap

## Part 1. Foundations

Build a foundation in R and learn the basic workflow of data analysis.

| Chapter | Tutorial | Script |
|---|---|---|
| 01 | [Hello R](docs/01_hello_r.Rmd) | [R](scripts/01_hello_r.R) |
| 02 | [Basic Syntax](docs/02_basic_syntax.Rmd) | [R](scripts/02_basic_syntax.R) |
| 03 | [Vectors](docs/03_vectors.Rmd) | [R](scripts/03_vectors.R) |
| 04 | [Data Frame](docs/04_data_frame.Rmd) | [R](scripts/04_data_frame.R) |
| 05 | [Basic Statistics](docs/05_basic_statistics.Rmd) | [R](scripts/05_basic_statistics.R) |
| 06 | [Visualization (Base R)](docs/06_visualization.Rmd) | [R](scripts/06_visualization.R) |
| 07 | [Real Data Analysis](docs/07_real_data_analysis.Rmd) | [R](scripts/07_real_data_analysis.R) |
| 08 | [Data Cleaning](docs/08_data_cleaning.Rmd) | [R](scripts/08_data_cleaning.R) |
| 09 | [ggplot2 Basics](docs/09_ggplot2_basics.Rmd) | [R](scripts/09_ggplot2_basics.R) |

## Part 2. Programming for Data Analysis

Learn programming and data-handling techniques that make analysis more
flexible and reusable.

| Chapter | Tutorial | Script |
|---|---|---|
| 10 | [Functions](docs/10_functions.Rmd) | [R](scripts/10_functions.R) |
| 11 | [Program Flow (Conditions and Loops)](docs/11_program_flow.Rmd) | [R](scripts/11_program_flow.R) |
| 12 | [Matrices, Lists, and Factors](docs/12_matrix_list_factor.Rmd) | [R](scripts/12_matrix_list_factor.R) |
| 13 | [String Processing](docs/13_string_processing.Rmd) | [R](scripts/13_string_processing.R) |
| 14 | [Date and Time](docs/14_date_time.Rmd) | [R](scripts/14_date_time.R) |

## Part 3. Data Analysis

Apply R to practical data manipulation, transformation, visualization,
statistics, and data exchange.

| Chapter | Tutorial | Script |
|---|---|---|
| 15 | [Data Manipulation with dplyr](docs/15_data_manipulation_dplyr.Rmd) | [R](scripts/15_data_manipulation_dplyr.R) |
| 16 | [Data Joining and Reshaping](docs/16_data_joining_reshaping.Rmd) | [R](scripts/16_data_joining_reshaping.R) |
| 17 | [Advanced ggplot2](docs/17_advanced_ggplot2.Rmd) | [R](scripts/17_advanced_ggplot2.R) |
| 18 | [Statistical Analysis](docs/18_statistical_analysis.Rmd) | [R](scripts/18_statistical_analysis.R) |
| 19 | [Import and Export](docs/19_import_export.Rmd) | [R](scripts/19_import_export.R) |

## Part 4. Practical R

Connect R with databases, reproducible reporting, interactive
applications, and complete analysis workflows.

| Chapter | Tutorial | Script |
|---|---|---|
| 20 | [Database Connectivity](docs/20_database_connectivity.Rmd) | [R](scripts/20_database_connectivity.R) |
| 21 | [R Markdown](docs/21_r_markdown.Rmd) | [R](scripts/21_r_markdown.R) |
| 22 | [Shiny Basics](docs/22_shiny_basics.Rmd) | [R](scripts/22_shiny_basics.R) |
| 23 | [Built-in Datasets](docs/23_built_in_datasets.Rmd) | [R](scripts/23_built_in_datasets.R) |
| 24 | [End-to-End Analysis Project](docs/24_end_to_end_analysis.Rmd) | [R](scripts/24_end_to_end_analysis.R) |

------------------------------------------------------------------------

# Final Project

Chapter 24 brings together the techniques introduced throughout the
manual into a single use case:

**Retail Sales Performance Analysis**

The project starts with raw CSV data and follows the complete workflow:

``` text
Business Question
        ↓
     Raw CSV
        ↓
      Import
        ↓
      Inspect
        ↓
     Validate
        ↓
       Clean
        ↓
    Transform
        ↓
     Analyze
        ↓
   Statistics
        ↓
   Visualize
        ↓
   Interpret
        ↓
 R Markdown Report
        ↓
 Reproducibility
```

The project includes CSV data import, data quality validation, missing
value handling, string cleaning, date processing, `dplyr`
transformation, `tidyr` reshaping, descriptive statistics, sales
analysis, `ggplot2` visualization, built-in dataset analysis, R Markdown
reporting, and reproducibility checks.

------------------------------------------------------------------------

# Repository Structure

``` text
R-Basic-Manual/
├── apps/       # Shiny applications
├── data/       # Sample datasets
├── docs/       # R Markdown tutorials and reports
├── output/     # Created by Chapter 19 (ignored by Git)
├── tools/      # Release and chapter checks
├── scripts/    # Executable R scripts
├── usecases/   # Independent projects and a reusable template
├── R-Basic-Manual.Rproj
└── README.md
```

Generated HTML files from R Markdown are excluded from Git tracking and
can be reproduced from the corresponding `.Rmd` files.

------------------------------------------------------------------------

# Learning Style

Each chapter follows a hands-on approach:

1.  Introduce the concept
2.  Explain why the technique is useful
3.  Demonstrate it with executable R code
4.  Inspect the output
5.  Apply the technique to data
6.  Connect it with previous chapters

The emphasis is on **learning R by actually running and modifying
code**.

------------------------------------------------------------------------

# Data Analysis Mindset

As the chapters progress, the focus moves from individual functions
toward a repeatable analytical process.

``` text
Understand
    ↓
Inspect
    ↓
Validate
    ↓
Clean
    ↓
Transform
    ↓
Summarize
    ↓
Visualize
    ↓
Interpret
```

The important question is not only *which R function should I use?*, but
*what question am I trying to answer, and what analysis is needed to
answer it?*

------------------------------------------------------------------------

# Recommended Environment

Use a recent version of R. The native pipe (`|>`) in later chapters
requires R 4.1 or newer. RStudio is convenient for opening the project,
knitting reports, and running the Shiny app.

Chapter 01 uses base R. Install missing packages as you reach each topic.
For example, run `install.packages("ggplot2")` once before Chapter 09
if you do not already have it.

| Task | Packages |
|---|---|
| Plot data | `ggplot2` |
| Transform, join, and reshape data | `dplyr`, `tidyr` |
| Read and write Excel files | `readxl`, `writexl` |
| Query SQLite | `DBI`, `RSQLite` |
| Knit and render reports | `knitr`, `rmarkdown` |
| Run interactive apps | `shiny` |
| Parse JSON and request demo tasks in UC23 | `jsonlite`, `curl` |
| Train the UC16 sales model | `xgboost` 3.x |

For the full collection use R 4.4 or newer and follow the
[UC16 local setup](usecases/uc16_sales_prediction/README.md).
The default examples run offline once dependencies are available.

HTML reports also require Pandoc. In the R session you plan to use,
check that `rmarkdown::pandoc_available()` returns `TRUE`.

------------------------------------------------------------------------

# How to Use This Repository

Clone the repository in a terminal:

``` bash
git clone https://github.com/toshiyuki-nose/R-Basic-Manual.git
cd R-Basic-Manual
```

Open [R-Basic-Manual.Rproj](R-Basic-Manual.Rproj) in RStudio, or start R
in the repository root. Run the following examples in the R console.

## Run a script

``` r
source("scripts/01_hello_r.R")
```

Look for `Hello R` and `Script finished successfully!`. Use the roadmap
above to open the tutorial and script for each chapter.

## Knit a report

Open an `.Rmd` file in RStudio and click **Knit**, or run:

``` r
rmarkdown::render("docs/24_end_to_end_analysis.Rmd")
```

The report is saved as `docs/24_end_to_end_analysis.html`. Keep the
default knit directory (the document's folder). Scripts run from the
project root and use `data/` and `output/`. When knitting, chunks run
from `docs/` and use `../data/` and `../output/` to reach the same folders.

## Work with files and SQLite

- **Chapter 19** creates `output/` and writes `analysis_result_19.csv`,
  `analysis_result_19.txt`, `analysis_result_19.xlsx`, `analysis_result_19.rds`,
  and `category_sales_summary_19.csv`. Running the script or knitting the
  tutorial again replaces these files.
- **Chapter 20** opens `data/sample_database_20.sqlite` in read-only mode.
  If the file is missing, check the working directory and restore the sample
  file. Each query closes its connection even if it fails.

## Run the Chapter 22 app

``` r
shiny::runApp("apps/shiny_sales_22")
```

Use **Stop** in RStudio or press Ctrl+C in a terminal to stop the app.

------------------------------------------------------------------------


# What You Will Learn

By completing the manual, you will have practiced:

-   R syntax and data structures
-   Vectors and data frames
-   Basic statistics
-   Data visualization
-   Data cleaning
-   Functions
-   Data aggregation
-   Conditions, loops, matrices, lists, and factors
-   String processing
-   Date and time processing
-   Data manipulation with `dplyr`
-   Joining and reshaping data
-   Advanced visualization with `ggplot2`
-   Statistical analysis
-   Data import and export
-   Database connectivity
-   R Markdown
-   Shiny
-   Built-in datasets
-   End-to-End data analysis

The goal is not to master every feature of R. The goal is to build a
foundation for using R as a practical **data analysis tool**.

------------------------------------------------------------------------

# Practical projects

## Phase 2 · Business analysis

Start with [UC01: Data Quality Validation](usecases/uc01_data_quality_validation/README.md)
to check a shipment file before calculating sales totals.
Explore [UC02: Sales KPI Analysis](usecases/uc02_sales_kpi_analysis/README.md)
to explain revenue changes using order volume and average order value.
Use [UC03: ETL Pipeline](usecases/uc03_etl_pipeline/README.md) to combine
CSV and Excel orders, review rejected rows, and verify a SQLite load.
Try [UC04: Customer Analysis](usecases/uc04_customer_analysis/README.md)
to compare customer groups using RFM scores.
Explore [UC05: ABC and Pareto Analysis](usecases/uc05_abc_analysis/README.md)
to see which products account for most sales.
Apply those priorities in [UC06: Inventory Analysis](usecases/uc06_inventory_analysis/README.md)
to review stockouts, reorder points and idle inventory.

## Phase 3-A · Statistical analysis

1. [UC07: Hypothesis Testing](usecases/uc07_hypothesis_testing/README.md) — How large is a difference in mean delivery times?
2. [UC08: Correlation Analysis](usecases/uc08_correlation_analysis/README.md) — How much can one store change a correlation?
3. [UC09: Regression Analysis](usecases/uc09_regression_analysis/README.md) — Does adding staff hours improve predictions for unseen stores?

## Phase 3-B · Forecasting, simulation and experiments

1. [UC10: Sales Forecasting](usecases/uc10_sales_forecasting/README.md) — Can a trend and seasonal model improve on last year's sales?
2. [UC11: Monte Carlo Simulation](usecases/uc11_monte_carlo_simulation/README.md) — Which stock levels balance profit and shortage risk?
3. [UC12: A/B Testing](usecases/uc12_ab_testing/README.md) — Is the change in conversion large enough to justify rollout?

## Phase 4-A · Machine learning

1. [UC13: Customer Segmentation](usecases/uc13_customer_segmentation/README.md) — How do K-means clusters compare with RFM rules?
2. [UC14: Purchase Prediction](usecases/uc14_purchase_prediction/README.md) — How does a probability cutoff change the number of buyers reached?
3. [UC15: Customer Churn Prediction](usecases/uc15_churn_prediction/README.md) — When does a forest outperform a single decision tree?

## Phase 4-B · Applied machine learning and data mining

1. [UC16: Sales Prediction](usecases/uc16_sales_prediction/README.md) — Can XGBoost use campaign plans to predict daily sales?
2. [UC17: Anomaly Detection](usecases/uc17_anomaly_detection/README.md) — Which order spikes or drops warrant review?
3. [UC18: Recommendation System](usecases/uc18_recommendation_system/README.md) — Can item similarity beat popularity?
4. [UC19: Market Basket Analysis](usecases/uc19_market_basket_analysis/README.md) — Which products appear together more often than expected?
5. [UC20: Text Mining](usecases/uc20_text_mining/README.md) — Which words characterize each support topic?

## Phase 5 · Applications and automation

1. [UC21: Interactive Dashboard](usecases/uc21_interactive_dashboard/README.md) — How do sales change by region and product category?
2. [UC22: Automated Reporting](usecases/uc22_automated_reporting/README.md) — How can one template generate a report for every region?
3. [UC23: REST API Integration](usecases/uc23_rest_api_integration/README.md) — How can we check an API response before exporting task counts?
4. [UC24: Machine Learning App](usecases/uc24_machine_learning_app/README.md) — How does a decision threshold affect missed purchases and false alarms?
5. [UC25: End-to-End Analytics](usecases/uc25_end_to_end_analytics/README.md) — How can daily sales records become a validated seven-day forecast?

To explore the interactive examples, run one command at a time in the RStudio
console from the repository root. Stop the first app before starting the next.

```r
shiny::runApp("usecases/uc21_interactive_dashboard")
shiny::runApp("usecases/uc24_machine_learning_app")
```

The HTML reports are static. UC23 uses local sample data by default.
Its README explains how to request live data separately.

## Build your own case

Try the [use case template](usecases/README.md) to build and test a small
analysis outside the 24 chapters.

Regardless of the technology used next, the core analytical workflow
remains:

``` text
Import
  ↓
Validate
  ↓
Transform
  ↓
Analyze
  ↓
Visualize
  ↓
Report
```

------------------------------------------------------------------------

# Author

**Toshiyuki Nose**
