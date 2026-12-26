# Rebuild the synthetic training exercise in a fresh R session.
set.seed(150)
n <- 600
x <- data.frame(customer_id = sprintf("C%03d", seq_len(n)),
                split = rep(c("train","test"), c(480,120)),
                inactive_days = sample(0:60, n, replace = TRUE),
                tickets = rpois(n, 1.5), tenure_months = sample(1:48, n, replace = TRUE),
                sessions = rpois(n, 6))
prob <- with(x, plogis(-3 + 2.6 * (inactive_days > 35) + 1.9 * (tickets >= 3) +
                       1.5 * (sessions < 5) + 1.8 * (tenure_months < 9 & tickets > 0)))
x$churned <- rbinom(n, 1, prob)
write.csv(x, "data/sample.csv", row.names = FALSE)
