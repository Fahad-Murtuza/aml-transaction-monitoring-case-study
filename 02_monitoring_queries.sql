-- STEP 2 OF 2: THE MONITORING RULES (run ONE query at a time)
-- Uses the full column names from the CSV. Tested in SQLite on the 20 synthetic rows.

-- QUERY 1: Potential structuring
-- 3 or more transfers between $2,500 and $2,999 within a 2-day window
-- ($3,000 is the funds-transmittal recordkeeping / Travel Rule threshold)
-- Expected result: CUST-104 (Marcus Vance), 4 transfers, $11,700
SELECT
    Customer_ID,
    Customer_Name,
    COUNT(*) AS tx_count,
    SUM(Amount_USD) AS total_amount_usd,
    MIN(Tx_Date) AS first_tx,
    MAX(Tx_Date) AS last_tx
FROM remittance_transactions
WHERE Amount_USD BETWEEN 2500 AND 2999
GROUP BY Customer_ID, Customer_Name
HAVING COUNT(*) >= 3
   AND julianday(MAX(Tx_Date)) - julianday(MIN(Tx_Date)) <= 2;

-- QUERY 2: High-risk corridor with unverified POA or POI
-- Expected result: TXN-9009 and TXN-9010 (CUST-209, Ghana, $4,200 + $4,300)
SELECT
    Transaction_ID,
    Customer_ID,
    Customer_Name,
    Destination_Country,
    Amount_USD,
    POI_Status,
    POA_Status
FROM remittance_transactions
WHERE Corridor_Risk = 'High'
  AND (POA_Status = 'Unverified' OR POI_Status = 'Unverified');

-- QUERY 3A: Velocity spike, single transfer above 5x the monthly baseline
-- Expected result: TXN-9015 (16.0x), TXN-9016 (15.3x), TXN-9010 (10.8x), TXN-9009 (10.5x)
-- Limitation: looks at one transfer at a time, so split transfers are missed (see 3B)
SELECT
    Transaction_ID,
    Customer_ID,
    Customer_Name,
    Tx_Date,
    Amount_USD,
    Avg_Monthly_Baseline_USD,
    ROUND(Amount_USD * 1.0 / Avg_Monthly_Baseline_USD, 1) AS baseline_multiple
FROM remittance_transactions
WHERE Amount_USD > (Avg_Monthly_Baseline_USD * 5)
ORDER BY baseline_multiple DESC;

-- QUERY 3B: Velocity, customer's monthly total above 2x the monthly baseline
-- Expected result: CUST-312 (32.2x), CUST-209 (21.3x), CUST-104 (19.5x), CUST-405 (2.8x)
-- Note: customers at 1.7x to 1.9x sit just below the 2x line (below-the-line group)
SELECT
    Customer_ID,
    Customer_Name,
    strftime('%Y-%m', Tx_Date) AS month,
    SUM(Amount_USD) AS month_total_usd,
    MAX(Avg_Monthly_Baseline_USD) AS baseline_usd,
    ROUND(SUM(Amount_USD) * 1.0 / MAX(Avg_Monthly_Baseline_USD), 1) AS baseline_multiple
FROM remittance_transactions
GROUP BY Customer_ID, Customer_Name, month
HAVING SUM(Amount_USD) > 2 * MAX(Avg_Monthly_Baseline_USD)
ORDER BY baseline_multiple DESC;

-- QUERY 4: Pilot (Unlimited) accounts sending to a High-risk corridor or with pending SOF
-- Expected result: TXN-9017 and TXN-9018 (CUST-405, Ghana, $14,000 each, SOF Pending)
SELECT
    Transaction_ID,
    Customer_ID,
    Customer_Name,
    Customer_Tier,
    Destination_Country,
    Amount_USD,
    SOF_Status
FROM remittance_transactions
WHERE Customer_Tier = 'Pilot (Unlimited)'
  AND (Corridor_Risk = 'High' OR SOF_Status = 'Pending')
ORDER BY Amount_USD DESC;

-- QUERY 5: Monthly total above the customer's monthly send limit
-- Expected result: CUST-104 ($11,700), CUST-209 ($8,500), CUST-312 ($9,650); limit $5,000 each
SELECT
    Customer_ID,
    Customer_Name,
    Customer_Tier,
    strftime('%Y-%m', Tx_Date) AS month,
    SUM(Amount_USD) AS month_total_usd,
    CAST(Monthly_Limit_USD AS INTEGER) AS monthly_limit_usd
FROM remittance_transactions
WHERE Monthly_Limit_USD <> 'Unlimited'
GROUP BY Customer_ID, Customer_Name, Customer_Tier, month, Monthly_Limit_USD
HAVING SUM(Amount_USD) > CAST(Monthly_Limit_USD AS INTEGER);
