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
totals <- sapply(c("Central","East","West"),function(r) sales_view(x,r)$summary$sales_jpy)
stopifnot(all(totals == c(188400,159600,174000)), sum(totals)==s$sales_jpy)
# Use --render to exercise the full batch twice without touching local reports.
if ("--render" %in% commandArgs(trailingOnly=TRUE)) {
  manifest <- render_batch(x, tmp)
  stopifnot(nrow(manifest)==4, identical(manifest,render_batch(x,tmp)))
  for (i in seq_len(nrow(manifest))) {
    html <- readLines(file.path(tmp,manifest$file[i]),warn=FALSE)
    stopifnot(any(grepl(paste("Area:",manifest$region[i]),html,fixed=TRUE)),
              any(grepl(formatC(manifest$sales_jpy[i],format="f",digits=0,big.mark=","),html,fixed=TRUE)))
  }
}
message("PASS: UC22 checks, repeatability and CSV round trips.")
