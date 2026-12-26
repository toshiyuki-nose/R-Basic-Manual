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
stopifnot(s$received==92,s$loaded==90,s$held==2,s$sales_jpy==3536125,
          abs(s$model_mae-991.2939)<0.001, s$baseline_mae==1672.5,
          nrow(a$future)==7, all(a$future$forecast > a$future$lower),
          all(a$future$forecast < a$future$upper))
db <- file.path(tmp,"warehouse.sqlite")
stopifnot(identical(analyze(database=db),analyze(database=db)))
raw <- readLines("data/sample.csv")
writeLines(raw[-3],path)
fails(analyze(path,db),"consecutive")
changed <- raw[1:91]
changed[91] <- "2025-03-31,99999"
writeLines(changed,path)
b <- analyze(path)
stopifnot(b$summary$held==0, identical(a$backtest$forecast,b$backtest$forecast))
check_rollback <- function() {
  con <- DBI::dbConnect(RSQLite::SQLite(),db)
  on.exit(DBI::dbDisconnect(con))
  before <- DBI::dbReadTable(con,"daily")
  DBI::dbExecute(con,"CREATE TRIGGER fail BEFORE INSERT ON daily BEGIN SELECT RAISE(ABORT,'forced failure'); END")
  fails(analyze(path,db),"forced failure")
  stopifnot(identical(before,DBI::dbReadTable(con,"daily")),
            nrow(DBI::dbReadTable(con,"rejected"))==2)
}
check_rollback()
message("PASS: UC25 checks, repeatability and CSV round trips.")
