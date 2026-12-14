-- Q5: Does fraud empty the sender's account exactly to zero?
SELECT type,
       isFraud,
       COUNT(*) AS txn_count,
       SUM(CASE WHEN oldbalanceOrg > 0
                 AND ABS(amount - oldbalanceOrg) < 0.01
                 AND newbalanceOrig = 0
                THEN 1 ELSE 0 END) AS full_drain
FROM transactions
WHERE type IN ('TRANSFER', 'CASH_OUT')
GROUP BY type, isFraud;
