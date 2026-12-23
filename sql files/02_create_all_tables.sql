-- Section 1: Create raw staging table
-- Purpose: Store the original Kaggle dataset before cleaning

CREATE TABLE raw_online_retail (
    invoice_no   TEXT,
    stock_code   TEXT,
    description  TEXT,
    quantity     TEXT,
    invoice_date TEXT,
    unit_price   TEXT,
    customer_id  TEXT,
    country      TEXT
);

-- Check the first 10 imported records
SELECT *
FROM raw_online_retail
LIMIT 10;

-- Check the total number of records imported
SELECT COUNT(*) AS total_records
FROM raw_online_retail;


