# Extract a daily feed. Hold every occurrence of a repeated valid date.
clean_sales <- function(path) {
  if (!file.exists(path)) stop("Missing sales file.")
  widths <- count.fields(path, sep=",", quote='"', comment.char="")
  if (length(widths)<2 || anyNA(widths) || any(widths != 2)) stop("Malformed feed.")
  raw <- read.csv(path, colClasses="character", check.names=FALSE, fill=FALSE)
  if (!identical(names(raw),c("date","sales_jpy"))) stop("Invalid header.")
  raw[] <- lapply(raw,trimws)
  dates <- as.Date(raw$date, format="%Y-%m-%d")
  invalid <- is.na(dates) | format(dates,"%Y-%m-%d") != raw$date
  duplicate <- duplicated(raw$date) | duplicated(raw$date,fromLast=TRUE)
  reason <- ifelse(invalid, "invalid_date", ifelse(duplicate, "duplicate_date",
            ifelse(!grepl("^[0-9]{1,9}$",raw$sales_jpy), "invalid_sales", "")))
  keep <- reason == ""
  good <- raw[keep, , drop=FALSE]
  good$sales_jpy <- as.numeric(good$sales_jpy)
  good <- good[order(good$date), ]
  rownames(good) <- NULL
  if (nrow(good)<42 || any(diff(as.numeric(as.Date(good$date))) != 1)) {
    stop("Need at least 42 consecutive valid days.")
  }
  rejected <- raw[!keep, , drop=FALSE]
  rejected$reason <- reason[!keep]
  list(daily=good, rejected=rejected)
}

project_sales <- function(days, horizon) {
  n <- nrow(days)
  dates <- as.Date(days$date)
  design <- function(day,index) data.frame(trend=index,weekday=factor(format(day,"%u"),levels=1:7))
  train <- design(dates,seq_len(n))
  train$sales <- days$sales_jpy
  fit <- lm(sales ~ trend + weekday, data=train)
  future <- max(dates) + seq_len(horizon)
  estimates <- predict(fit,design(future,n+seq_len(horizon)),interval="prediction")
  data.frame(date=as.character(future), forecast=estimates[,1], lower=estimates[,2],
             upper=estimates[,3],row.names=NULL)
}

# Compute the report from the rows actually read back from SQLite.
analyze <- function(path="data/sample.csv", database=":memory:") {
  batch <- clean_sales(path)
  con <- DBI::dbConnect(RSQLite::SQLite(),database)
  on.exit(DBI::dbDisconnect(con))
  DBI::dbWithTransaction(con, {
    DBI::dbExecute(con,"CREATE TABLE IF NOT EXISTS daily (date TEXT PRIMARY KEY, sales_jpy REAL NOT NULL)")
    DBI::dbExecute(con,"CREATE TABLE IF NOT EXISTS rejected (date TEXT, sales_jpy TEXT, reason TEXT)")
    for (name in names(batch)) {
      DBI::dbExecute(con,paste("DELETE FROM",name))
      if (nrow(batch[[name]])) DBI::dbAppendTable(con,name,batch[[name]])
    }
    d <- DBI::dbGetQuery(con,"SELECT * FROM daily ORDER BY date")
    held <- DBI::dbGetQuery(con,"SELECT * FROM rejected ORDER BY rowid")
    stopifnot(isTRUE(all.equal(d,batch$daily,tolerance=0,check.attributes=FALSE)),
              isTRUE(all.equal(held,batch$rejected,check.attributes=FALSE)))
    train <- head(d,-14)
    check <- project_sales(train,14)
    check$actual <- tail(d$sales_jpy,14)
    check$prior_week <- rep(tail(train$sales_jpy,7),2)
    future <- project_sales(d,7)
    summary <- data.frame(received=nrow(d)+nrow(held), loaded=nrow(d), held=nrow(held),
                          sales_jpy=sum(d$sales_jpy), daily_mean=mean(d$sales_jpy),
                          baseline_mae=mean(abs(check$actual-check$prior_week)),
                          model_mae=mean(abs(check$actual-check$forecast)),
                          next_week=sum(future$forecast))
    list(summary=summary, daily=d, rejected=held, backtest=check, future=future)
  })
}

export_results <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) stop("Cannot create output.")
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
