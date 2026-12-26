# Rebuild the synthetic training exercise in a fresh R session.
set.seed(140)
n <- 600
x <- data.frame(customer_id = sprintf("P%03d", seq_len(n)),
                split = rep(c("train","test"), c(480,120)),
                visits = rpois(n, 5), cart_items = rpois(n, 2),
                days_since_visit = sample(0:30, n, replace = TRUE))
prob <- with(x, plogis(-2 + 0.22 * visits + 0.65 * cart_items - 0.09 * days_since_visit))
x$purchased <- rbinom(n, 1, prob)
write.csv(x, "data/sample.csv", row.names = FALSE)
