# AML Transaction Monitoring and SAR Case Study

**Author:** Fahad Murtuza Mohd | linkedin.com/in/fahad-murtuza-98593821a

> **Synthetic data notice:** Every customer name, ID, and transaction in this project is fictional. It was created for professional portfolio demonstration. It does not represent real people, real company data, or actual regulatory filings.

## What this project shows

A small end-to-end anti-money laundering (AML) monitoring workflow for a cross-border remittance company (a money services business):

1. **Detect:** SQL rules that flag suspicious patterns
2. **Analyze:** Excel PivotTables that show where risk is concentrated
3. **Investigate and write:** a SAR-style investigative brief using the five W's (who, what, when, where, why)
4. **Recommend:** account actions and internal control fixes

## Dataset

20 synthetic transactions, $77,930 total, November 1 to 22, 2026, across 8 customers and three account tiers (Standard with a $5,000 monthly limit, Tier_2 with $15,000, and Pilot with no limit).

Fields: Transaction_ID, Customer_ID, Customer_Name, Customer_Tier, Monthly_Limit_USD, Tx_Date, Amount_USD, Destination_Country, Corridor_Risk, POI_Status, POA_Status, SOF_Status, Avg_Monthly_Baseline_USD.

## Monitoring rules (SQLite)

| Rule | What it flags | Result |
|---|---|---|
| Query 1 | 3 or more transfers of $2,500 to $2,999 within 2 days (just under the $3,000 recordkeeping and Travel Rule threshold) | CUST-104: 4 transfers, $11,700 |
| Query 2 | High-risk corridor with unverified POI or POA | CUST-209: $8,500 to Ghana, POA unverified |
| Query 3A | Single transfer above 5 times the monthly baseline | 4 transfers (CUST-312 and CUST-209) |
| Query 3B | Monthly total above 2 times the baseline | CUST-312, CUST-209, CUST-104, CUST-405 |
| Query 4 | Pilot (Unlimited) account sending to a high-risk corridor or with pending source of funds | CUST-405: 2 x $14,000 to Ghana |
| Query 5 | Monthly total above the customer's send limit | CUST-104, CUST-209, CUST-312 |

## Key findings

- **CUST-405 (Pilot, unlimited):** two same-day $14,000 transfers to a high-risk corridor with source of funds pending. Month total is $42,500, nearly 3 times baseline. Recommended: suspend unlimited privilege and escalate for SAR review.
- **CUST-104 (Standard):** four transfers of $2,900 or $2,950 in 48 hours, $11,700 total, just under $3,000 each. Recommended: SAR review for possible structuring.
- **Control gap:** three of the five Standard-tier customers exceeded their $5,000 monthly limit, which points to a cap-enforcement weakness.
- **Concentration:** high-risk corridors are 30% of transactions but 58.9% of dollars; one customer is 54.5% of total volume.

## Files

- `remittance_transactions.csv`: the synthetic dataset
- `01_setup_table.sql`: creates the table and loads the data
- `02_monitoring_queries.sql`: the monitoring rules
- `AML_Transaction_Monitoring_CaseStudy.xlsx`: raw data and PivotTables
- `AML_Investigative_Case_File_SAR_Brief.pdf`: the investigative brief
- Screenshots of query results and the pivot dashboard

## How to run it

1. Open any SQLite tool (for example DB Browser for SQLite, or an online SQLite editor).
2. Run `01_setup_table.sql` once. It should return 20 transactions and $77,930.
3. Run the queries in `02_monitoring_queries.sql` one at a time and compare each with the expected result written above it.

## Assumptions and limitations

- Corridor risk ratings (High, Medium, Low) are illustrative internal assumptions, not FATF listings. Alerts are based on behavior (amounts, timing, verification gaps), never on a customer's name or nationality.
- The dataset is small and hand-built, so the rules are easy to trigger. A real system has far more noise and false positives, and thresholds need tuning.
- Thresholds used: $3,000 (funds-transmittal recordkeeping and Travel Rule) and a $2,000 SAR threshold for money services businesses. Verify current regulations before relying on them.
- SAR filing decisions belong to the BSA officer. This project only recommends.
