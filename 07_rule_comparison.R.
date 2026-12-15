library(DBI)
library(dplyr)

con <- dbConnect(RSQLite::SQLite(),
                 "/Users/majdodeh/Documents/payments- fraud analysis/paysim.db")

df <- dbGetQuery(con, "
  SELECT step, type, amount, oldbalanceOrg, newbalanceOrig,
         isFraud, isFlaggedFraud
  FROM transactions
  WHERE type IN ('TRANSFER', 'CASH_OUT')")

df <- df %>%
  mutate(hour       = step %% 24,
         full_drain = oldbalanceOrg > 0 &
           abs(amount - oldbalanceOrg) < 0.01 &
           newbalanceOrig == 0,
         night      = hour >= 2 & hour <= 6,
         big_amount = amount > quantile(amount, 0.99))

eval_rule <- function(flag, fraud, amount) {
  tp <- sum(flag & fraud == 1)
  fp <- sum(flag & fraud == 0)
  fn <- sum(!flag & fraud == 1)
  data.frame(flagged       = sum(flag),
             caught        = tp,
             false_alarms  = fp,
             recall_pct    = round(100 * tp / (tp + fn), 2),
             precision_pct = round(100 * tp / max(tp + fp, 1), 2),
             value_caught  = round(sum(amount[flag & fraud == 1])))
}

results <- bind_rows(
  existing_rule = eval_rule(df$isFlaggedFraud == 1, df$isFraud, df$amount),
  big_amount    = eval_rule(df$big_amount,          df$isFraud, df$amount),
  night_hours   = eval_rule(df$night,               df$isFraud, df$amount),
  full_drain    = eval_rule(df$full_drain,          df$isFraud, df$amount),
  .id = "rule")

results

# Combined rule: full drain OR very large amount
df <- df %>% mutate(combo = full_drain | big_amount)

results <- bind_rows(
  results,
  eval_rule(df$combo, df$isFraud, df$amount) %>% mutate(rule = "full_drain_or_big"))

# Simple economics: each alert costs 100 units to review manually
cost_per_alert <- 100
results <- results %>%
  mutate(review_cost = flagged * cost_per_alert,
         net_benefit = value_caught - review_cost)

results.
