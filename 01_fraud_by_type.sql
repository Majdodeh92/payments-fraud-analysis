-- Q1: Where does fraud concentrate? Volume and fraud rate by transaction type
SELECT type,
       COUNT(*) AS txn_count,
       ROUND(SUM(amount), 0) AS total_amount,
       SUM(isFraud) AS fraud_count,
       ROUND(100.0 * SUM(isFraud) / COUNT(*), 3) AS fraud_rate_pct
FROM transactions
GROUP BY type
ORDER BY fraud_count DESC;
