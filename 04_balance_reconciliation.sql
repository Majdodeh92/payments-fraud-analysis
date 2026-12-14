-- Q4: Data quality - do sender balances reconcile (old balance - amount = new balance)?
SELECT type,
       isFraud,
       COUNT(*) AS txn_count,
       SUM(CASE WHEN ABS(oldbalanceOrg - amount - newbalanceOrig) > 0.01
                THEN 1 ELSE 0 END) AS mismatches
FROM transactions
WHERE type IN ('TRANSFER', 'CASH_OUT')
GROUP BY type, isFraud;
