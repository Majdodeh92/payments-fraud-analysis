-- Q3: How much fraud value does the existing rule catch vs miss?
SELECT isFlaggedFraud,
       COUNT(*) AS fraud_count,
       ROUND(SUM(amount), 0) AS fraud_amount
FROM transactions
WHERE isFraud = 1
GROUP BY isFlaggedFraud;
