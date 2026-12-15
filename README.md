# Payments Fraud Analysis

Analysis of 6.36M simulated mobile-money transactions (PaySim) using SQL and R: where fraud concentrates, how well the existing detection rule performs, and which rule design would catch more fraud at an acceptable cost. A Power BI dashboard and one-page management summary are in progress.

## Business question

Where does fraud concentrate, how well does the existing detection rule perform, and which rule or threshold would reduce fraud losses at an acceptable cost to legitimate customers?

## Data

- Source: [PaySim – Synthetic Financial Datasets For Fraud Detection](https://www.kaggle.com/datasets/ealaxi/paysim1) (Kaggle)
- 6,362,620 transactions over 744 hourly steps (30 days)
- Key fields: transaction type, amount, sender/recipient balances before and after, fraud label (`isFraud`), existing rule flag (`isFlaggedFraud`)

## Tools

- SQL (SQLite via DB Browser for SQLite)
- R (rule evaluation and analysis)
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

   ![Fraud rate by hour of day](charts/01_fraud_by_hour.png)

7. **Rule comparison (R): precision vs. recall trade-off.** Four rules were evaluated on TRANSFER and CASH_OUT transactions:

   | Rule | Recall | Precision | Fraud value caught |
   | --- | --- | --- | --- |
   | Existing rule | 0.19% | 100% | 0.08B |
   | Amount above 99th percentile | 16.0% | 4.8% | 8.17B |
   | Night hours (02:00–06:00) | 20.7% | 35.7% | 2.62B |
   | Full drain | 97.5% | 100% | 10.55B |

   Full drain dominates on every metric, but it catches 97.5% of cases and only 87.5% of value: the 205 cases it misses average about 7.4M each. The large-amount rule catches much of that value but creates 26,388 false alarms, so it works best as a complement rather than on its own.

   ![Fraud transaction amounts vs legitimate](charts/03_amount_distribution.png)

8. **Recommendation: a two-tier rule catches 99.9% of fraud value.** Combining full drain with the large-amount rule raises recall to 99.4% and value caught to 12.04B of 12.06B (99.9%). The extra 26,541 alerts recover about 1.49B, roughly 56K per additional alert, so the combination pays off as long as reviewing an alert costs less than that. Proposed design:
   - **Tier 1 – full drain:** automatic block (zero false positives in this data).
   - **Tier 2 – large amount only:** manual review rather than block, to avoid stopping 26K legitimate customers.

   ![Share of fraud value caught by each rule](charts/02_rule_comparison.png)

   *Caveats:* the cost model assumes 100 units per review and excludes customer friction from delayed legitimate payments. The 99th-percentile threshold was set and tested on the same data; in practice it should be validated on a holdout period.


## Repository structure

- `01`–`06` `.sql` files: SQL queries, one per business question
- `07_rule_comparison.R`: rule comparison in R
- `08_charts.R` and `charts/`: charts produced in R (ggplot2)
- Power BI dashboard and management summary: in progress

## How to reproduce

1. Download `PS_20174392719_1491204439457_log.csv` from the [Kaggle dataset](https://www.kaggle.com/datasets/ealaxi/paysim1) (not included in this repo because of its size).
2. Import it into a SQLite database named `paysim.db` in this folder, as a table called `transactions` (for example with DB Browser for SQLite: File → Import → Table from CSV file).
3. Run the queries in `01`–`06` against `paysim.db`.
4. In R, with the working directory set to this folder, run `07_rule_comparison.R`, then `08_charts.R` (it sources script 07 and saves the charts to `charts/`).
   Packages: `DBI`, `RSQLite`, `dplyr`, `ggplot2`, `scales`.

## Limitations

The data is synthetic. Findings illustrate the analytical approach and would need validation on real transaction data.
