# Worker for check_chapters.R. Executed only in a disposable chapter copy.
path <- commandArgs(TRUE)[1]
stopifnot(length(path) == 1L, file.exists("chapter_assertions.R"),
          grepl("^(scripts|docs)/[0-9]{2}_", path))
id <- substr(basename(path), 1, 2)
options(warn = 1)
if (endsWith(path, ".Rmd")) {
  html <- rmarkdown::render(path, quiet = TRUE)
  lines <- readLines(html, warn = FALSE, encoding = "UTF-8")
  stopifnot(any(grepl("</html>", lines)),
            !any(grepl("## Error in|## Error:", lines)))
} else {
  source(path, encoding = "UTF-8")
}

if (id == "19") {
  sales <- read.csv("data/sample_sales_19.csv")
  expected <- aggregate(sales ~ category, sales, sum)
  base <- "output/analysis_result_19."
  for (item in list(read.csv(paste0(base, "csv")), read.delim(paste0(base, "txt")),
                    readxl::read_xlsx(paste0(base, "xlsx")), readRDS(paste0(base, "rds")))) {
    stopifnot(isTRUE(all.equal(as.data.frame(item), expected, check.attributes = FALSE)))
  }
  totals <- read.csv("output/category_sales_summary_19.csv")
  stopifnot(sum(totals$total_sales) == sum(sales$sales, na.rm = TRUE))
}
if (id == "20" && endsWith(path, ".R")) {
  stopifnot(nrow(sales_data) > 0)
  probe <- new.env()
  failed <- try(with_sales_db(function(con) {
    probe$con <- con
    DBI::dbExecute(con, "DELETE FROM sales WHERE 0")
  }), silent = TRUE)
  stopifnot(inherits(failed, "try-error"), !DBI::dbIsValid(probe$con))
  database_path <- "data/missing.sqlite"
  stopifnot(inherits(try(with_sales_db(identity), silent = TRUE), "try-error"),
            !file.exists(database_path))
}
if (id == "22" && endsWith(path, ".R")) {
  source("apps/shiny_sales_22/app.R")
  shiny::testServer(server, {
    session$setInputs(region = "Osaka", minimum_sales = 2000)
    stopifnot(sum(filtered_data()$sales) == 8000, grepl("8,000", output$total_sales))
    session$setInputs(region = "Tokyo", minimum_sales = 5000)
    stopifnot(nrow(filtered_data()) == 0, !is.null(output$sales_plot))
  })
}
if (id == "01") stopifnot(result == 30)
if (id == "24") {
  stopifnot(kpi$transactions == 23, kpi$total_sales == 194700,
            sum(category_summary$total_sales) == kpi$total_sales,
            sum(region_summary$total_sales) == kpi$total_sales,
            sum(monthly_summary$total_sales) == kpi$total_sales)
}
