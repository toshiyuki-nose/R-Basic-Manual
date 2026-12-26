read_sample <- function(path) {
  if (!file.exists(path)) stop("Missing input: ", path)
  fields <- c("demand", "weight")
  widths <- count.fields(path, sep = ",", quote = '"', comment.char = "")
  if (length(widths) < 2 || anyNA(widths) || any(widths != length(fields))) {
    stop("Empty or malformed input.")
  }
  x <- read.csv(path, colClasses = "character", check.names = FALSE,
                fileEncoding = "UTF-8", fill = FALSE)
  if (anyDuplicated(names(x)) || !setequal(names(x), fields)) stop("Invalid header.")
  x[] <- lapply(x, trimws)
  if (anyNA(x) || any(x == "") || any(x == "NA")) stop("Missing value.")
  for (key in fields) {
    if (any(!grepl("^[0-9]+$", x[[key]]))) stop("Invalid number: ", key)
    x[[key]] <- as.numeric(x[[key]])
    if (any(!is.finite(x[[key]]) | x[[key]] > 1e9)) stop("Number out of range.")
  }
  x
}

# Save and restore the caller's random-number state, including an absent seed.
draw_demand <- function(x, trials, seed) {
  had_seed <- exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
  if (had_seed) previous <- get(".Random.seed", envir = .GlobalEnv)
  on.exit({
    if (had_seed) assign(".Random.seed", previous, envir = .GlobalEnv)
    else if (exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)) {
      rm(".Random.seed", envir = .GlobalEnv)
    }
  })
  set.seed(seed, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")
  u <- runif(trials)
  breaks <- cumsum(x$weight) / sum(x$weight)
  x$demand[findInterval(u, breaks) + 1L]
}

# One selling period. Unsold units can be salvaged at a reduced price.
profit_jpy <- function(demand, quantity) {
  sold <- pmin(demand, quantity)
  1500 * sold + 300 * (quantity - sold) - 900 * quantity - 25000
}

analyze <- function(path = "data/sample.csv", trials = 10000L, seed = 42L) {
  stopifnot(is.numeric(trials), length(trials) == 1, trials >= 2, trials <= 1e6,
            trials == floor(trials), is.numeric(seed), length(seed) == 1,
            seed >= 0, seed <= .Machine$integer.max, seed == floor(seed))
  x <- read_sample(path)
  if (anyDuplicated(x$demand)) stop("Duplicate demand.")
  if (any(x$weight <= 0)) stop("Weights must be positive.")
  x <- x[order(x$demand), ]
  draws <- draw_demand(x, trials, seed)
  # Reuse the same draws so every stocking policy faces identical demand.
  policies <- c(70, 100, 130)
  summary <- do.call(rbind, lapply(policies, function(q) {
    profit <- profit_jpy(draws, q)
    exact <- profit_jpy(x$demand, q)
    data.frame(units = q, trials, seed, mean_jpy = mean(profit),
               exact_mean_jpy = weighted.mean(exact, x$weight),
               mcse_jpy = sd(profit) / sqrt(trials),
               loss_pct = 100 * mean(profit < 0),
               exact_loss_pct = 100 * weighted.mean(exact < 0, x$weight),
               shortage_pct = 100 * mean(draws > q),
               p05_jpy = unname(quantile(profit, 0.05, type = 1)),
               p95_jpy = unname(quantile(profit, 0.95, type = 1)))
  }))
  distribution <- data.frame(demand = x$demand, probability = x$weight / sum(x$weight),
                             observed = tabulate(match(draws, x$demand), nbins = nrow(x)))
  for (q in policies) distribution[[paste0("profit_", q)]] <- profit_jpy(x$demand, q)
  list(summary = summary, distribution = distribution)
}

export_results <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) stop("Cannot create output.")
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
