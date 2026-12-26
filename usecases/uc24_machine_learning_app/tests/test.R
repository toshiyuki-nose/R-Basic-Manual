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
stopifnot(all(s$flagged == c(59,25,10)), all(s$hits==c(24,12,7)),
          all(diff(a$scenarios$probability)>0))
source("app.R")
altered <- customers
altered$purchased[altered$split=="test"] <- 0
stopifnot(identical(coef(fit),coef(fit_model(altered))))
fails(score_case(fit,-1,2,3,0.5),"Invalid scenario")
shiny::testServer(server, {
  session$setInputs(visits=5,cart=2,days=7,threshold=0.5)
  base <- scenario()$probability
  stopifnot(abs(base - 0.4610885)<1e-6, !scenario()$flagged, evaluation()$flagged==25)
  session$setInputs(threshold=0.3)
  stopifnot(scenario()$probability==base, scenario()$flagged,evaluation()$flagged==59)
  session$setInputs(cart=3,threshold=0.5)
  stopifnot(scenario()$probability>base,grepl("61.5%",output$cards$html,fixed=TRUE),
            !is.null(output$curve), grepl("120",output$metrics))
  session$setInputs(visits=0,cart=0,days=30)
  stopifnot(scenario()$probability<0.01)
})
message("PASS: UC24 checks, repeatability and CSV round trips.")
