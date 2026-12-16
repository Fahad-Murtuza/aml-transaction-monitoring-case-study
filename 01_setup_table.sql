-- STEP 1 OF 2: SET UP THE TABLE (run this file once)
-- Creates the table with FULL column names and loads the 20 synthetic transactions.
-- All names and transactions are fictional (portfolio project).

DROP TABLE IF EXISTS remittance_transactions;

CREATE TABLE remittance_transactions (
  Transaction_ID TEXT,
  Customer_ID TEXT,
  Customer_Name TEXT,
  Customer_Tier TEXT,
  Monthly_Limit_USD TEXT,          -- text because Pilot accounts say 'Unlimited'
  Tx_Date TEXT,                    -- format YYYY-MM-DD
  Amount_USD INTEGER,
  Destination_Country TEXT,
  Corridor_Risk TEXT,              -- internal illustrative rating, not a FATF listing
  POI_Status TEXT,
  POA_Status TEXT,
  SOF_Status TEXT,
  Avg_Monthly_Baseline_USD INTEGER
);

INSERT INTO remittance_transactions VALUES
  ('TXN-9001', 'CUST-101', 'Maria Garcia', 'Standard', '5000', '2026-11-01', 450, 'Mexico', 'Low', 'Verified', 'Verified', 'Not Required', 500),
  ('TXN-9002', 'CUST-102', 'Rajesh Patel', 'Tier_2', '15000', '2026-11-02', 1200, 'India', 'Low', 'Verified', 'Verified', 'Not Required', 1300),
  ('TXN-9003', 'CUST-103', 'Ana Santos', 'Standard', '5000', '2026-11-03', 350, 'Philippines', 'Low', 'Verified', 'Verified', 'Not Required', 400),
  ('TXN-9004', 'CUST-104', 'Marcus Vance', 'Standard', '5000', '2026-11-04', 2950, 'Colombia', 'Medium', 'Verified', 'Verified', 'Not Required', 600),
  ('TXN-9005', 'CUST-104', 'Marcus Vance', 'Standard', '5000', '2026-11-04', 2900, 'Colombia', 'Medium', 'Verified', 'Verified', 'Not Required', 600),
  ('TXN-9006', 'CUST-104', 'Marcus Vance', 'Standard', '5000', '2026-11-05', 2950, 'Colombia', 'Medium', 'Verified', 'Verified', 'Not Required', 600),
  ('TXN-9007', 'CUST-104', 'Marcus Vance', 'Standard', '5000', '2026-11-05', 2900, 'Colombia', 'Medium', 'Verified', 'Verified', 'Not Required', 600),
  ('TXN-9008', 'CUST-105', 'David Kim', 'Tier_2', '15000', '2026-11-06', 800, 'South Korea', 'Low', 'Verified', 'Verified', 'Not Required', 900),
  ('TXN-9009', 'CUST-209', 'Kwame Mensah', 'Standard', '5000', '2026-11-07', 4200, 'Ghana', 'High', 'Verified', 'Unverified', 'Not Required', 400),
  ('TXN-9010', 'CUST-209', 'Kwame Mensah', 'Standard', '5000', '2026-11-08', 4300, 'Ghana', 'High', 'Verified', 'Unverified', 'Not Required', 400),
  ('TXN-9011', 'CUST-405', 'Vikram Desai', 'Pilot (Unlimited)', 'Unlimited', '2026-11-09', 14500, 'India', 'Low', 'Verified', 'Verified', 'Verified', 15000),
  ('TXN-9012', 'CUST-101', 'Maria Garcia', 'Standard', '5000', '2026-11-10', 500, 'Mexico', 'Low', 'Verified', 'Verified', 'Not Required', 500),
  ('TXN-9013', 'CUST-102', 'Rajesh Patel', 'Tier_2', '15000', '2026-11-12', 1150, 'India', 'Low', 'Verified', 'Verified', 'Not Required', 1300),
  ('TXN-9014', 'CUST-312', 'Elena Rostova', 'Standard', '5000', '2026-11-14', 250, 'Poland', 'Low', 'Verified', 'Verified', 'Not Required', 300),
  ('TXN-9015', 'CUST-312', 'Elena Rostova', 'Standard', '5000', '2026-11-18', 4800, 'Nigeria', 'High', 'Verified', 'Verified', 'Not Required', 300),
  ('TXN-9016', 'CUST-312', 'Elena Rostova', 'Standard', '5000', '2026-11-18', 4600, 'Nigeria', 'High', 'Verified', 'Verified', 'Not Required', 300),
  ('TXN-9017', 'CUST-405', 'Vikram Desai', 'Pilot (Unlimited)', 'Unlimited', '2026-11-19', 14000, 'Ghana', 'High', 'Verified', 'Verified', 'Pending', 15000),
  ('TXN-9018', 'CUST-405', 'Vikram Desai', 'Pilot (Unlimited)', 'Unlimited', '2026-11-19', 14000, 'Ghana', 'High', 'Verified', 'Verified', 'Pending', 15000),
  ('TXN-9019', 'CUST-103', 'Ana Santos', 'Standard', '5000', '2026-11-20', 380, 'Philippines', 'Low', 'Verified', 'Verified', 'Not Required', 400),
  ('TXN-9020', 'CUST-105', 'David Kim', 'Tier_2', '15000', '2026-11-22', 750, 'South Korea', 'Low', 'Verified', 'Verified', 'Not Required', 900);

-- CHECK: this should return 20 and 77930
SELECT COUNT(*) AS tx_count, SUM(Amount_USD) AS total_usd FROM remittance_transactions;
