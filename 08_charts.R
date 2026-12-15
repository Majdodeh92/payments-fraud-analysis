library(ggplot2)
library(scales)

out <- "/Users/majdodeh/Documents/payments- fraud analysis/charts"
dir.create(out, showWarnings = FALSE)

# Chart 1: fraud rate by hour of day (all transactions)
hourly <- dbGetQuery(con, "
  SELECT step % 24 AS hour, COUNT(*) AS txn, SUM(isFraud) AS fraud
  FROM transactions GROUP BY hour")
hourly$rate <- 100 * hourly$fraud / hourly$txn

p1 <- ggplot(hourly, aes(hour, rate)) +
  geom_line(color = "#C0392B", linewidth = 1) +
  geom_point(color = "#C0392B") +
  scale_x_continuous(breaks = 0:23) +
  labs(title = "Fraud rate peaks overnight",
       subtitle = "Share of transactions that are fraud, by hour of day",
       x = "Hour of day", y = "Fraud rate (%)") +
  theme_minimal(base_size = 12)
ggsave(file.path(out, "01_fraud_by_hour.png"), p1,
       width = 9, height = 5, dpi = 150, bg = "white")

# Chart 2: share of fraud value caught by each rule
total_fraud <- sum(df$amount[df$isFraud == 1])
results$value_pct <- 100 * results$value_caught / total_fraud

p2 <- ggplot(results, aes(reorder(rule, value_pct), value_pct)) +
  geom_col(fill = "#2C7FB8") +
  geom_text(aes(label = paste0(round(value_pct, 1), "%  |  ",
                               comma(false_alarms), " false alarms")),
            hjust = -0.05, size = 3.5) +
  coord_flip() +
  scale_y_continuous(limits = c(0, 150), breaks = seq(0, 100, 25)) +
  labs(title = "Combined rule recovers 99.9% of fraud value",
       subtitle = "Share of total fraud value caught, with false alarms",
       x = NULL, y = "Fraud value caught (%)") +
  theme_minimal(base_size = 12)
ggsave(file.path(out, "02_rule_comparison.png"), p2,
       width = 9, height = 5, dpi = 150, bg = "white")

# Chart 3: amount distribution, fraud vs legitimate
p3 <- ggplot(subset(df, amount > 0),
             aes(amount, fill = factor(isFraud,
                                       labels = c("Legitimate", "Fraud")))) +
  geom_density(alpha = 0.5) +
  scale_x_log10(labels = comma) +
  labs(title = "Fraud transactions are larger than legitimate ones",
       subtitle = "TRANSFER and CASH_OUT, amount on log scale",
       x = "Amount (log scale)", y = "Density", fill = NULL) +
  theme_minimal(base_size = 12)
ggsave(file.path(out, "03_amount_distribution.png"), p3,
       width = 9, height = 5, dpi = 150, bg = "white")

p1; p2; p3

# Readable rule names for chart 2
results$rule_label <- c("Existing rule", "Large amount (top 1%)",
                        "Night hours (02-06)", "Full drain",
                        "Full drain + large amount")

p2 <- p2 + aes(x = reorder(results$rule_label, results$value_pct))
ggsave(file.path(out, "02_rule_comparison.png"), p2,
       width = 10, height = 5, dpi = 150, bg = "white")

# Fraud in red, legitimate in grey for chart 3
p3 <- p3 + scale_fill_manual(values = c("Legitimate" = "grey70",
                                        "Fraud" = "#C0392B"))
ggsave(file.path(out, "03_amount_distribution.png"), p3,
       width = 9, height = 5, dpi = 150, bg = "white")

p2; p3