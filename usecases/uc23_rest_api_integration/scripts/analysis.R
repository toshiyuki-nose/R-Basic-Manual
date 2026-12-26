# Only a fixed public demonstration endpoint is contacted, with explicit opt-in.
fetch_tasks <- function() {
  handle <- curl::new_handle(timeout = 15, connecttimeout = 8, followlocation = FALSE)
  curl::curl_fetch_memory("https://jsonplaceholder.typicode.com/todos?userId=1", handle)
}

parse_tasks <- function(body) {
  items <- jsonlite::fromJSON(body, simplifyVector = FALSE)
  if (!is.list(items) || !length(items) || !is.null(names(items))) stop("Expected a JSON array.")
  positive_id <- function(z) is.numeric(z) && length(z)==1 && is.finite(z) && z>0 && z==floor(z)
  valid <- function(t) {
    is.list(t) && positive_id(t$id) && positive_id(t$userId) && t$userId == 1 &&
      is.character(t$title) && length(t$title)==1 && nzchar(trimws(t$title)) &&
      is.logical(t$completed) && length(t$completed)==1 && !is.na(t$completed)
  }
  if (!all(vapply(items, valid, logical(1)))) stop("Invalid task schema.")
  tasks <- data.frame(id = vapply(items, function(t) t$id, numeric(1)),
                      completed = vapply(items, function(t) t$completed, logical(1)))
  if (anyDuplicated(tasks$id)) stop("Duplicate task.")
  tasks[order(tasks$id), ]
}

analyze <- function(path = "data/sample.json", live = FALSE, request = fetch_tasks) {
  if (live) {
    response <- request()
    if (response$status_code != 200) stop("HTTP status ", response$status_code)
    body <- rawToChar(response$content)
  } else {
    if (!file.exists(path)) stop("Missing fixture.")
    body <- paste(readLines(path, encoding = "UTF-8"), collapse = "\n")
  }
  tasks <- parse_tasks(body)
  summary <- data.frame(source = if (live) "live" else "fixture", tasks = nrow(tasks),
                        completed = sum(tasks$completed), open = sum(!tasks$completed),
                        completion_pct = 100 * mean(tasks$completed))
  list(summary = summary, tasks = tasks)
}

export_results <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) stop("Cannot create output.")
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
