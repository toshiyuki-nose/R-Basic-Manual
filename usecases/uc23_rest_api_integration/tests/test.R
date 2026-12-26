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
stopifnot(s$source=="fixture",s$tasks==12,s$completed==5,s$open==7)
response <- function(status,body) list(status_code=status,content=charToRaw(body))
ok <- function() response(200,'[{"userId":1,"id":2,"title":"Demo","completed":true}]')
live <- analyze(live=TRUE, request=ok)
stopifnot(live$summary$source=="live",live$summary$completion_pct==100)
fails(analyze(live=TRUE,request=function() response(503,"down")),"HTTP status 503")
fails(analyze(live=TRUE,request=function() stop("timeout")),"timeout")
fails(parse_tasks("[]"),"JSON array")
fails(parse_tasks('[{"id":2}]'),"schema")
fails(parse_tasks('[{"userId":1,"id":2,"title":"x","completed":"false"}]'),"schema")
fails(parse_tasks('[{"userId":1,"id":2,"title":"x","completed":true},{"userId":1,"id":2,"title":"y","completed":false}]'),"Duplicate")
fails(parse_tasks("{"),"")
message("PASS: UC23 checks, repeatability and CSV round trips.")
