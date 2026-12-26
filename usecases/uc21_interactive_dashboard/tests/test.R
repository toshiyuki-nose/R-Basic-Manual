source("scripts/analysis.R")
tmp <- tempfile("case-")
stopifnot(dir.create(tmp))
path <- file.path(tmp, "sample.csv")
fails <- function(expr, pattern) {
  error <- tryCatch(force(expr),error=identity)
  stopifnot(inherits(error,"error"),grepl(pattern,conditionMessage(error),fixed=TRUE))
}
a <- analyze()
s <- a$summary
export_results(a,tmp)
files <- list.files(tmp,full.names=TRUE)
stopifnot(length(files)==length(a))
for (key in names(a)) {
  actual <- read.csv(file.path(tmp,paste0(key,".csv")),colClasses="character",na.strings="")
  expected <- a[[key]]
  stopifnot(identical(names(actual),names(expected)), nrow(actual)==nrow(expected))
  for (name in names(expected)) {
    column <- expected[[name]]
    if (is.numeric(column)) {
      stopifnot(isTRUE(all.equal(as.numeric(actual[[name]]),column,check.attributes=FALSE)))
    } else stopifnot(identical(actual[[name]],as.character(column)))
  }
}
hashes <- tools::md5sum(files)
export_results(analyze(),tmp)
stopifnot(identical(hashes,tools::md5sum(files)))
x <- read_sample("data/sample.csv")
stopifnot(s$orders == 72, s$sales_jpy == 522000, s$aov_jpy == 7250,
          sum(a$monthly$sales_jpy) == s$sales_jpy)
bad <- rbind(x[1:4,1:5],x[1,1:5])
write.csv(bad,path,row.names=FALSE)
fails(analyze(path),"Duplicate")
fails(sales_view(x,"Unknown"),"No matching")
source("app.R")
shiny::testServer(server, {
  session$setInputs(region="All",category="All")
  stopifnot(selected()$summary$orders == 72)
  session$setInputs(region="East",category="Tech")
  stopifnot(selected()$summary$sales_jpy == 63600, nrow(selected()$orders) == 6,
            all(selected()$orders$region == "East"), grepl("63,600",output$cards$html),
            grepl("Tech",output$details), !is.null(output$trend))
  session$setInputs(region="West", category="All")
  stopifnot(selected()$summary$sales_jpy == 174000)
})
message("PASS: UC21 checks, repeatability and CSV round trips.")
