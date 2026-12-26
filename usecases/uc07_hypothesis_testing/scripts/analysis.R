read_sample <- function(path) {
  if (!file.exists(path)) stop("Missing input: ", path)
  fields <- c("shipment_id", "route", "hours")
  widths <- count.fields(path, sep = ",", quote = '"', comment.char = "")
  if (length(widths) < 2 || anyNA(widths) || any(widths != length(fields))) {
    stop("Empty or malformed input.")
  }
  x <- read.csv(path, colClasses = "character", check.names = FALSE,
                fileEncoding = "UTF-8", fill = FALSE)
  if (anyDuplicated(names(x)) || !setequal(names(x), fields)) stop("Invalid header.")
  x[] <- lapply(x, trimws)
  if (anyNA(x) || any(x == "") || any(x == "NA")) stop("Missing value.")
  if (anyDuplicated(x$shipment_id)) stop("Duplicate ID.")
  for (key in c("hours")) {
    if (any(!grepl("^[0-9]+([.][0-9]+)?$", x[[key]]))) stop("Invalid number: ", key)
    x[[key]] <- as.numeric(x[[key]])
    if (any(!is.finite(x[[key]]) | x[[key]] > 1e9)) stop("Number out of range.")
  }
  x
}

analyze <- function(path = "data/sample.csv") {
  x <- read_sample(path)
  if (!all(x$route %in% c("North", "South")) || any(x$hours <= 0)) {
    stop("Expected North or South and positive hours.")
  }
  groups <- split(x$hours, factor(x$route, levels = c("North", "South")))
  if (any(lengths(groups) < 2)) stop("Need at least two observations per route.")
  if (all(vapply(groups, sd, numeric(1)) == 0)) stop("No within-group variation.")
  fit <- t.test(groups$South, groups$North, alternative = "two.sided",
                var.equal = FALSE, conf.level = 0.95)
  stats <- data.frame(route = names(groups), shipments = lengths(groups),
                      mean_hours = sapply(groups, mean), sd_hours = sapply(groups, sd),
                      row.names = NULL)
  result <- data.frame(difference_hours = mean(groups$South) - mean(groups$North),
                       lower = fit$conf.int[1], upper = fit$conf.int[2],
                       t = unname(fit$statistic), df = unname(fit$parameter),
                       p_value = fit$p.value, alpha = 0.05,
                       decision = if (fit$p.value < 0.05) "Reject H0" else "Do not reject H0")
  list(summary = result, routes = stats)
}

export_results <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) stop("Cannot create output.")
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
