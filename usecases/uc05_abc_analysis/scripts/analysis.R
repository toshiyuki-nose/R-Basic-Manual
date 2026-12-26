read_sales <- function(path) {
  if (!file.exists(path)) stop("Input file not found: ", path)
  fields <- c("line_id", "product_id", "product_name", "sales_jpy")
  widths <- count.fields(path, sep = ",", quote = '"', comment.char = "")
  if (length(widths) < 2) stop("Expected at least one sales line.")
  if (anyNA(widths) || any(widths != 4)) stop("Expected four fields per line.")
  x <- read.csv(path, colClasses = "character", check.names = FALSE,
                fileEncoding = "UTF-8", fill = FALSE)
  if (anyDuplicated(names(x)) || !setequal(names(x), fields)) stop("Invalid header.")
  x[] <- lapply(x, trimws)
  if (anyNA(x) || any(x == "") || any(x == "NA")) stop("Missing sales data.")
  if (anyDuplicated(x$line_id)) stop("Duplicate line ID.")
  if (anyDuplicated(unique(x[c("product_id", "product_name")])$product_id)) {
    stop("Conflicting names for the same product ID.")
  }
  if (any(!grepl("^[0-9]+$", x$sales_jpy))) stop("Expected non-negative whole yen.")
  x$sales_jpy <- as.numeric(x$sales_jpy)
  total <- sum(x$sales_jpy)
  if (total == 0 || total > 2^53 - 1) stop("Expected a positive, exact total in yen.")
  x
}

analyze_abc <- function(path = "data/sample.csv", a_cut = 0.80, b_cut = 0.95) {
  stopifnot(is.numeric(a_cut), length(a_cut) == 1, is.numeric(b_cut),
            length(b_cut) == 1, 0 < a_cut, a_cut < b_cut, b_cut < 1)
  x <- read_sales(path)
  total <- sum(x$sales_jpy)
  p <- aggregate(sales_jpy ~ product_id + product_name, x, sum)
  p <- p[order(-p$sales_jpy, p$product_id, method = "radix"), ]
  rownames(p) <- NULL
  p$position <- seq_len(nrow(p))
  p$cumulative_jpy <- cumsum(p$sales_jpy)
  p$share_pct <- round(100 * p$sales_jpy / total, 2)
  p$cumulative_pct <- round(100 * p$cumulative_jpy / total, 2)

  # Each tied group starts at the share contributed by strictly higher sellers.
  first <- match(p$sales_jpy, p$sales_jpy)
  before <- (p$cumulative_jpy - p$sales_jpy)[first] / total
  p$class <- ifelse(before < a_cut, "A", ifelse(before < b_cut, "B", "C"))

  classes <- do.call(rbind, lapply(c("A", "B", "C"), function(label) {
    selected <- p$class == label
    data.frame(class = label, products = sum(selected),
               sales_jpy = sum(p$sales_jpy[selected]))
  }))
  classes$product_pct <- round(100 * classes$products / nrow(p), 2)
  classes$sales_pct <- round(100 * classes$sales_jpy / total, 2)
  top_n <- ceiling(nrow(p) / 5)
  summary <- data.frame(lines = nrow(x), products = nrow(p), sales_jpy = total,
                        a_cut_pct = 100 * a_cut, b_cut_pct = 100 * b_cut,
                        top20_products = top_n, top20_sales_pct = p$cumulative_pct[top_n])
  stopifnot(sum(classes$sales_jpy) == total, sum(classes$products) == nrow(p),
            tail(p$cumulative_jpy, 1) == total)
  list(summary = summary, products = p, classes = classes)
}

export_abc <- function(results, folder = "output") {
  if (!dir.exists(folder) && !dir.create(folder, recursive = TRUE)) {
    stop("Cannot create output directory: ", folder)
  }
  for (key in names(results)) {
    write.csv(results[[key]], file.path(folder, paste0(key, ".csv")),
              row.names = FALSE, fileEncoding = "UTF-8")
  }
}
