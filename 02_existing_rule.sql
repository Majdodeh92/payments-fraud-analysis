-- Q2: How well does the existing rule (isFlaggedFraud) perform?
SELECT isFraud, isFlaggedFraud, COUNT(*) AS n
FROM transactions
GROUP BY isFraud, isFlaggedFraud;
