read_sample <- function(path) {
  if (!file.exists(path)) stop("Missing input: ", path)
  fields <- c("customer_id", "item", "phase")
  widths <- count.fields(path, sep = ",", quote = '"', comment.char = "")
  if (length(widths) < 2 || anyNA(widths) || any(widths != length(fields))) {
    stop("Empty or malformed input.")
  }
  x <- read.csv(path, colClasses = "character", check.names = FALSE,
                fileEncoding = "UTF-8", fill = FALSE)
  if (anyDuplicated(names(x)) || !setequal(names(x), fields)) stop("Invalid header.")
  x[] <- lapply(x, trimws)
  if (anyNA(x) || any(x == "") || any(x == "NA")) stop("Missing value.")
  if (anyDuplicated(x[c("customer_id","item")])) stop("Duplicate record.")
  x
}

# Cosine similarity from binary purchase histories.
recommend <- function(history, k = 3L) {
  if (!nrow(history)) stop("Empty history.")
  purchases <- as.matrix(table(history$customer_id, history$item))
  shared <- crossprod(purchases)
  popularity <- diag(shared)
  similarity <- shared / sqrt(outer(popularity, popularity))
  diag(similarity) <- 0
  do.call(rbind, lapply(seq_len(nrow(purchases)), function(i) {
    seen <- purchases[i, ] > 0
    candidates <- colnames(purchases)[!seen]
    if (length(candidates) < k) stop("Too few unseen items.")
    score <- colSums(similarity[seen, !seen, drop = FALSE])
    freq <- popularity[!seen]
    ranked <- order(-score, -freq, candidates, method = "radix")[seq_len(k)]
    popular <- order(-freq, candidates, method = "radix")[seq_len(k)]
    data.frame(customer_id = rownames(purchases)[i], position = seq_len(k),
               item = candidates[ranked], score = unname(score[ranked]),
               popular_item = candidates[popular], row.names = NULL)
  }))
}

analyze <- function(path = "data/sample.csv") {
  x <- read_sample(path)
  if (!all(x$phase %in% c("history", "next"))) stop("Invalid phase.")
  history <- subset(x, phase == "history")
  target <- subset(x, phase == "next")
  if (!setequal(target$customer_id, history$customer_id) || anyDuplicated(target$customer_id)) {
    stop("Need one next item per customer.")
  }
  rec <- recommend(history)
  rec$held_out <- target$item[match(rec$customer_id, target$customer_id)]
  summary <- do.call(rbind, lapply(c("popular_item","item"), function(key) {
    hit <- rec[[key]] == rec$held_out
    data.frame(method = key, customers = nrow(target), hits = sum(hit),
               hit_rate = sum(hit) / nrow(target),
               mrr = sum(1 / rec$position[hit]) / nrow(target))
  }))
  list(summary = summary, recommendations = rec)
}

export_results <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) stop("Cannot create output.")
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }
}
