-- Q6: Fraud rate by hour of day (step = hour since simulation start)
SELECT step % 24 AS hour_of_day,
       COUNT(*) AS txn_count,
       SUM(isFraud) AS fraud_count,
       ROUND(100.0 * SUM(isFraud) / COUNT(*), 3) AS fraud_rate_pct
FROM transactions
GROUP BY hour_of_day
ORDER BY hour_of_day;
