read_sample <- function(path) {
  if (!file.exists(path)) stop("Missing input: ", path)
  fields <- c("ticket_id", "topic", "text")
  widths <- count.fields(path, sep = ",", quote = '"', comment.char = "")
  if (length(widths) < 2 || anyNA(widths) || any(widths != length(fields))) {
    stop("Empty or malformed input.")
  }
  x <- read.csv(path, colClasses = "character", check.names = FALSE,
                fileEncoding = "UTF-8", fill = FALSE)
  if (anyDuplicated(names(x)) || !setequal(names(x), fields)) stop("Invalid header.")
  x[] <- lapply(x, trimws)
  if (anyNA(x) || any(x == "") || any(x == "NA")) stop("Missing value.")
  if (anyDuplicated(x$ticket_id)) stop("Duplicate record.")
  x
}

analyze <- function(path = "data/sample.csv") {
  x <- read_sample(path)
  x <- x[order(x$ticket_id), ]
  stopwords <- c("a","an","the","to","for","is","my","please","again","still","and","of")
  tokens <- lapply(strsplit(chartr("ABCDEFGHIJKLMNOPQRSTUVWXYZ", "abcdefghijklmnopqrstuvwxyz",
                                 x$text), "[^a-z]+"), function(words) {
    words[nchar(words) > 1 & !words %in% stopwords]
  })
  if (any(!lengths(tokens))) stop("Ticket without usable words.")
  terms <- sort(unique(unlist(tokens)))
  counts <- t(vapply(tokens, function(w) tabulate(match(w, terms), nbins = length(terms)),
                     integer(length(terms))))
  if (length(terms) == 1) counts <- matrix(counts, ncol = 1)
  df <- colSums(counts > 0)
  idf <- log((1 + nrow(x)) / (1 + df)) + 1
  tfidf <- sweep(counts / rowSums(counts), 2, idf, "*")
  frequencies <- data.frame(term = terms, occurrences = colSums(counts), tickets = df, idf)
  frequencies <- frequencies[order(-frequencies$occurrences, terms), ]
  ranked <- do.call(rbind, lapply(sort(unique(x$topic)), function(topic) {
    values <- colMeans(tfidf[x$topic == topic, , drop = FALSE])
    idx <- order(-values, terms)
    keep <- head(idx[values[idx] > 0], 5)
    data.frame(topic, position = seq_along(keep), term = terms[keep], score = values[keep])
  }))
  summary <- data.frame(tickets = nrow(x), topics = length(unique(x$topic)),
                        tokens = sum(counts), vocabulary = length(terms))
  list(summary = summary, frequencies = frequencies, keywords = ranked)
}

export_results <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) stop("Cannot create output.")
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
