# SQL Business Insights — Banking Fraud Detection

## 1. Project scope

This analysis uses the supplied `transactions_cleaned_49997.csv` file, containing **49,997 transaction records and 11 columns**. The findings below are calculated from this sample only; they should not be generalized to the original six-million-record PaySim dataset or to real bank-wide fraud rates.

The SQL analysis is based on `fraud_detection_eda.sql`. The same dataset was independently analysed to calculate and verify the figures in this document.

## 2. Executive summary

| Metric | Result |
|---|---:|
| Total transactions | 49,997 |
| Fraudulent transactions | 100 |
| Legitimate transactions | 49,897 |
| Fraud rate | 0.2000% |
| Total transaction amount | 7,813,202,023.78 |
| Total amount in fraudulent transactions | 57,393,771.84 |
| Average fraudulent transaction amount | 573,937.72 |
| Smallest fraudulent transaction | 164.00 |
| Largest fraudulent transaction | 10,000,000.00 |

Fraud represents a small share of the transaction count in this sample, but the 100 fraudulent transactions account for approximately 57.39 million in transaction value. The amount unit/currency is not specified in the supplied CSV, so values are reported without assigning a currency.

## 3. Fraud by transaction type

| Transaction type | All transactions | Fraud transactions | Fraud rate within type | Fraud amount |
|---|---:|---:|---:|---:|
| TRANSFER | 4,700 | 49 | 1.0426% | 28,870,606.76 |
| CASH_OUT | 13,756 | 51 | 0.3707% | 28,523,165.08 |
| CASH_IN | 8,992 | 0 | 0.0000% | 0.00 |
| DEBIT | 640 | 0 | 0.0000% | 0.00 |
| PAYMENT | 21,909 | 0 | 0.0000% | 0.00 |

**Insights**

- CASH_OUT has the largest number of fraudulent transactions (51), narrowly ahead of TRANSFER (49).
- TRANSFER has the higher fraud rate within its own transaction type: approximately 1.04%, compared with 0.37% for CASH_OUT.
- TRANSFER and CASH_OUT together account for all 100 fraud-labelled records in this sample.
- CASH_IN, DEBIT and PAYMENT have no fraud-labelled records in this sample. This does not establish that these transaction types are inherently fraud-free.

**Business implication:** Monitoring could prioritize TRANSFER and CASH_OUT activity, while retaining controls across all transaction types. A bank should consider both absolute fraud counts and fraud rates rather than ranking types by count alone.

## 4. Fraud transaction value and amount bands

| Amount band used in SQL | Fraud transactions | Total fraud amount | Average fraud amount |
|---|---:|---:|---:|
| Low: below 100,000 | 64 | 1,622,601.50 | 25,353.15 |
| Medium: 100,000–500,000 | 19 | 5,046,217.42 | 265,590.39 |
| High: above 500,000 | 17 | 50,724,952.92 | 2,983,820.76 |

**Insights**

- Most fraud-labelled transactions fall in the Low band (64 out of 100).
- The High band contains only 17 transactions but represents approximately **88.38% of the total fraudulent transaction amount**.
- The largest fraud-labelled transaction is 10,000,000.00.

**Business implication:** A monitoring strategy should not rely only on a high transaction-amount threshold. Lower-value transactions account for most fraud events by count, while high-value events account for most of the fraud amount. Both frequency-based and value-based alerts may be useful.

*The Low/Medium/High boundaries are the thresholds chosen in the SQL analysis; they are analytical categories, not validated bank risk thresholds.*

## 5. Sender and receiver account observations

### Sender accounts

- The 100 fraud-labelled transactions involve **100 distinct sender account IDs** in this sample.
- No sender appears more than once among the fraud-labelled transactions.
- Therefore, this sample does not show repeat fraudulent activity by the same sender ID.

### Receiver accounts

- The 100 fraud-labelled transactions involve **99 distinct receiver account IDs**.
- Receiver account `C410033330` appears in two fraud-labelled transactions.
- The two transactions directed to this receiver total **133,781.84**.

**Business implication:** The repeated receiver is a candidate for further review, but two records alone do not prove that the account is malicious. In a production setting, analysts could examine linked accounts, transaction timing, counterparties and subsequent fund movement.

## 6. Fraud by simulation step

The largest fraud counts by `step` are:

| Step | Fraud transactions | Total fraud amount |
|---:|---:|---:|
| 6 | 22 | 974,869.68 |
| 1 | 16 | 3,740,247.01 |
| 7 | 12 | 12,414,694.06 |
| 8 | 12 | 1,589,040.41 |
| 4 | 10 | 26,400,274.90 |
| 9 | 10 | 7,639,379.02 |
| 2 | 8 | 4,186,592.48 |
| 5 | 6 | 381,841.54 |
| 3 | 4 | 66,832.74 |

Step 6 has the most fraud records, while step 4 has the largest total fraud amount. The `step` field is the simulation's time-step variable (hourly increments in PaySim), not a real-world timestamp. The sample covers steps 1–9 only, so this analysis should be described as a pattern within the available simulation window, not as a general time-of-day trend.

## 7. Sender balance discrepancy analysis

The SQL calculation is:

`sender_balance_difference = amount - (oldbalanceOrg - newbalanceOrig)`

| Type | Fraud records | Total fraud amount | Total sender difference | Average sender difference |
|---|---:|---:|---:|---:|
| CASH_OUT | 51 | 28,523,165.08 | 726,073.00 | 14,236.73 |
| TRANSFER | 49 | 28,870,606.76 | 1,078,013.76 | 22,000.28 |

The aggregate differences are positive for both types. This indicates that, in aggregate, the transaction amount exceeds the recorded sender balance decrease under this formula. It does not mean every individual record has the same discrepancy. The calculation is a reconciliation signal for investigation, not proof of fraud by itself.

## 8. Receiver balance discrepancy analysis

The SQL calculation is:

`receiver_balance_difference = (newbalanceDest - oldbalanceDest) - amount`

| Type | Fraud records | Total fraud amount | Total receiver difference | Average receiver difference |
|---|---:|---:|---:|---:|
| CASH_OUT | 51 | 28,523,165.08 | 13,270,801.19 | 260,211.79 |
| TRANSFER | 49 | 28,870,606.76 | -24,285,072.08 | -495,613.72 |

The aggregate receiver difference is positive for CASH_OUT and negative for TRANSFER. In other words, the recorded receiver balance change is greater than the transaction amount in aggregate for CASH_OUT, and smaller than the transaction amount in aggregate for TRANSFER.

For the transaction-level receiver comparison:

| Type | Negative differences | Positive differences | Zero differences |
|---|---:|---:|---:|
| TRANSFER | 45 | 4 | 0 |
| CASH_OUT | 21 | 15 | 15 |

Most fraudulent TRANSFER records have a negative receiver difference. CASH_OUT records are more mixed, with negative, positive and zero differences. These are observed patterns in the supplied sample; simulated balance behaviour and the dataset's transaction mechanics should be considered before interpreting them as operational anomalies.

## 9. Recommendations for a banking fraud monitoring team

The following are proposed actions based on the patterns above, not actions tested by this analysis:

1. **Prioritize TRANSFER and CASH_OUT monitoring.** They contain all fraud-labelled records in this sample. Use both transaction counts and within-type fraud rates when assessing risk.
2. **Use amount-sensitive monitoring without ignoring small transactions.** Low-value frauds are more numerous, while high-value frauds account for most of the fraud amount.
3. **Review repeated receiver relationships.** Flag repeated receipt patterns for investigation, while requiring additional evidence before classifying an account as suspicious.
4. **Add balance-reconciliation checks.** Compare transaction amounts with sender and receiver balance movements and route material discrepancies for review.
5. **Monitor trends over time.** Use step-level or timestamp-level monitoring, but validate patterns over a longer period before setting time-based rules.
6. **Evaluate alert quality.** In a real deployment, measure precision, recall, false-positive rate and investigation workload before adopting rules.

## 10. Limitations and interpretation notes

- This is a 49,997-record subset, not the full six-million-record source dataset.
- There are only 100 fraud-labelled records, so percentages and patterns can be sensitive to a small number of transactions.
- The data is a PaySim-style simulated transaction dataset, not evidence of actual customer or bank activity.
- The `isFraud` field is treated as the supplied fraud label for this descriptive analysis.
- `isFlaggedFraud` is zero for every row in this sample. It therefore provides no variation for comparison in this subset; it was not used as the fraud outcome.
- The SQL amount bands (below 100,000; 100,000–500,000; above 500,000) are exploratory cut-offs.
- `step` is a simulation time step. Do not label it as a specific clock hour without a documented mapping.
- The currency/unit is not specified in the supplied file.
- Correlation or balance differences do not establish causation or prove an account is fraudulent.

## 11. Conclusion

The analysis identifies two transaction types—TRANSFER and CASH_OUT—as the only types containing fraud-labelled records in this 49,997-row sample. TRANSFER has the higher within-type fraud rate, while CASH_OUT has the slightly higher fraud count. Most fraud records are in the Low amount band, but the High band contributes the majority of the total fraudulent amount. One receiver appears twice, while no sender repeats among the fraud-labelled records. Sender and receiver balance comparisons also show differences worth further investigation.

These findings provide a descriptive starting point for the next project stage: building a Power BI dashboard that presents fraud KPIs, transaction-type comparisons, amount bands, simulation-step patterns, account observations and balance discrepancies.
