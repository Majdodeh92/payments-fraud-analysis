# Payments Fraud Analysis

End-to-end analysis of 6.36M simulated mobile-money transactions (PaySim) using SQL, R and Power BI, with a one-page management summary.

## Business question

Where does fraud concentrate, how well does the existing detection rule perform, and which rule or threshold would reduce fraud losses at an acceptable cost to legitimate customers?

## Data

- Source: [PaySim – Synthetic Financial Datasets For Fraud Detection](https://www.kaggle.com/datasets/ealaxi/paysim1) (Kaggle)
- 6,362,620 transactions over 744 hourly steps (30 days)
- Key fields: transaction type, amount, sender/recipient balances before and after, fraud label (`isFraud`), existing rule flag (`isFlaggedFraud`)

## Tools

- SQL (SQLite via DB Browser for SQLite)
- R (analysis and modelling) – in progress
- Power BI (KPI dashboard) – in progress

## Key findings

1. **Fraud is concentrated in two transaction types.** All 8,213 fraud cases occur in TRANSFER and CASH_OUT, which make up 43.5% of transactions. TRANSFER has a 4x higher fraud rate (0.77% vs 0.18%) and carries 42% of total value, making it the highest-priority monitoring target.

2. **The existing rule catches almost nothing.** The current rule (`isFlaggedFraud`) caught only 16 of 8,213 fraud cases (0.19% recall), with zero false positives. It is too conservative to be useful: 99.8% of fraud goes undetected.

3. **The rule misses 99.4% of stolen value.** Fraud totals 12.06B units. The existing rule caught 78M (0.6%) and missed 11.98B. The cases it catches are extreme outliers (average 4.86M vs 1.46M for missed cases), so its threshold is set far too high. Fraud is only 0.13% of transactions but about 1.05% of total value.

4. **Balance fields are unreliable for legitimate transactions.** 89% of legitimate CASH_OUT and 96% of legitimate TRANSFER transactions fail a basic reconciliation check (old balance − amount ≠ new balance). This is a data quality issue to raise before relying on balance fields in any model.

5. **A single "full drain" rule outperforms the existing rule by ~500x.** Fraudulent transactions almost always empty the sender's account exactly (amount = old balance, new balance = 0). This pattern covers 8,008 of 8,213 fraud cases (97.5% recall) and zero legitimate transactions, compared with 0.19% recall for the existing rule.
   *Caveat:* this clean separation is likely an artifact of the simulation. On real data, "full drain" should be treated as a strong feature within a broader model, not as a standalone rule.

6. **Fraud runs around the clock; legitimate activity does not.** Fraud volume is nearly flat (274–375 cases per hour of day), while legitimate volume drops sharply overnight. As a result, the fraud rate peaks at about 22% between 04:00 and 05:00. Hours 02:00–06:00 carry only 0.27% of transactions but 20.7% of all fraud, which supports stricter overnight thresholds at little cost to legitimate customers.
   *Caveat:* the flat fraud pattern may reflect how the simulation generated fraud.

7. *(in progress)*

## Repository structure

```
sql/        SQL queries, one file per business question
r/          R analysis
dashboard/  Power BI file and screenshots
report/     One-page management summary
```

## Limitations

The data is synthetic. Findings illustrate the analytical approach and would need validation on real transaction data.
