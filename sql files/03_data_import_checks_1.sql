-- Query 1: Display the first 10 records
-- Purpose: Understand how the imported data looks.
SELECT *
FROM raw_online_retail
LIMIT 10;

-- Query 2: Verify the total number of imported records
-- Purpose: Confirm the total number of records loaded
-- into the raw staging table.
SELECT COUNT(*) AS total_records
FROM raw_online_retail;

-- Query 3: Count the number of unique countries
-- Purpose: Identify the total number of distinct countries
-- represented in the imported dataset.
SELECT COUNT(DISTINCT country) AS total_countries
FROM raw_online_retail;

-- Query 4: Check missing values in all columns
-- Purpose: Identify columns containing missing or blank values.
SELECT
    COUNT(*) FILTER (WHERE invoice_no IS NULL OR BTRIM(invoice_no) = '') AS missing_invoice_no,
    COUNT(*) FILTER (WHERE stock_code IS NULL OR BTRIM(stock_code) = '') AS missing_stock_code,
    COUNT(*) FILTER (WHERE description IS NULL OR BTRIM(description) = '') AS missing_description,
    COUNT(*) FILTER (WHERE quantity IS NULL OR BTRIM(quantity) = '') AS missing_quantity,
    COUNT(*) FILTER (WHERE invoice_date IS NULL OR BTRIM(invoice_date) = '') AS missing_invoice_date,
    COUNT(*) FILTER (WHERE unit_price IS NULL OR BTRIM(unit_price) = '') AS missing_unit_price,
    COUNT(*) FILTER (WHERE customer_id IS NULL OR BTRIM(customer_id) = '') AS missing_customer_id,
    COUNT(*) FILTER (WHERE country IS NULL OR BTRIM(country) = '') AS missing_country
FROM raw_online_retail;

-- Query 5: Investigate records with missing descriptions
-- Purpose: Understand the characteristics of these records.
SELECT
    COUNT(*) AS total_missing_descriptions,
    COUNT(*) FILTER (
        WHERE unit_price = '0'
    ) AS zero_price_records,
    COUNT(*) FILTER (
        WHERE customer_id IS NULL
           OR BTRIM(customer_id) = ''
    ) AS missing_customer_records,
    COUNT(*) FILTER (
        WHERE quantity LIKE '-%'
    ) AS negative_quantity_records
FROM raw_online_retail
WHERE description IS NULL
   OR BTRIM(description) = '';

-- Query 6: Investigate records with missing CustomerID
-- Purpose: Understand the characteristics of records
-- where CustomerID is missing.
SELECT
    COUNT(*) AS total_missing_customer_records,
    COUNT(*) FILTER (
        WHERE description IS NULL
           OR BTRIM(description) = ''
    ) AS missing_description_records,
    COUNT(*) FILTER (
        WHERE description IS NOT NULL
          AND BTRIM(description) <> ''
    ) AS available_description_records,
    COUNT(*) FILTER (
        WHERE unit_price = '0'
    ) AS zero_price_records,
    COUNT(*) FILTER (
        WHERE quantity LIKE '-%'
    ) AS negative_quantity_records,
    COUNT(*) FILTER (
        WHERE invoice_no LIKE 'C%'
    ) AS cancellation_invoice_records
FROM raw_online_retail
WHERE customer_id IS NULL
   OR BTRIM(customer_id) = '';

-- Query 7: Check zero-price and non-zero-price records
-- among records with missing CustomerID.
SELECT
    COUNT(*) AS total_records,
    COUNT(*) FILTER (
        WHERE unit_price = '0'
    ) AS zero_price_records,
    COUNT(*) FILTER (
        WHERE unit_price <> '0'
    ) AS non_zero_price_records
FROM raw_online_retail
WHERE customer_id IS NULL
   OR BTRIM(customer_id) = '';

-- Query 8: Investigate zero-price records among records with missing CustomerID.
-- Purpose: Analyze zero-price transactions with missing CustomerID to identify negative-quantity records, non-negative-quantity
-- records, and cancellation invoices.
SELECT
    COUNT(*) AS total_zero_price_records,
    COUNT(*) FILTER (
        WHERE quantity LIKE '-%'
    ) AS negative_quantity_records,
    COUNT(*) FILTER (
        WHERE quantity NOT LIKE '-%'
    ) AS non_negative_quantity_records,
    COUNT(*) FILTER (
        WHERE invoice_no LIKE 'C%'
    ) AS cancellation_invoice_records
FROM raw_online_retail
WHERE (customer_id IS NULL OR BTRIM(customer_id) = '')
  AND unit_price = '0';

-- Query 9: Investigate negative-quantity records with missing CustomerID and non-zero UnitPrice.
-- Purpose: Identify negative-quantity transactions with missing CustomerID and non-zero UnitPrice, and check whether their
-- descriptions are available and invoices are cancellations.
SELECT
    COUNT(*) AS total_records,
    COUNT(*) FILTER (
        WHERE description IS NULL
           OR BTRIM(description) = ''
    ) AS missing_description_records,
    COUNT(*) FILTER (
        WHERE description IS NOT NULL
          AND BTRIM(description) <> ''
    ) AS available_description_records,
    COUNT(*) FILTER (
        WHERE invoice_no LIKE 'C%'
    ) AS cancellation_invoice_records
FROM raw_online_retail
WHERE (customer_id IS NULL OR BTRIM(customer_id) = '')
  AND quantity LIKE '-%'
  AND unit_price <> '0';

-- Query 10: Count distinct cancellation invoices among records with missing CustomerID.
-- Purpose: Count the total records and distinct cancellation invoices among negative-quantity transactions with missing
-- CustomerID and non-zero UnitPrice.
SELECT
    COUNT(*) AS total_cancellation_records,
    COUNT(DISTINCT invoice_no) AS distinct_cancellation_invoices
FROM raw_online_retail
WHERE (customer_id IS NULL OR BTRIM(customer_id) = '')
  AND quantity LIKE '-%'
  AND unit_price <> '0'
  AND invoice_no LIKE 'C%';

-- Query 11: Identify exact duplicate records
-- Purpose: Find rows where all eight column values repeat.
SELECT
    invoice_no,
    stock_code,
    description,
    quantity,
    invoice_date,
    unit_price,
    customer_id,
    country,
    COUNT(*) AS occurrence_count
FROM raw_online_retail
GROUP BY
    invoice_no,
    stock_code,
    description,
    quantity,
    invoice_date,
    unit_price,
    customer_id,
    country
HAVING COUNT(*) > 1
ORDER BY occurrence_count DESC
LIMIT 10;

-- Query 12: Calculate duplicate groups and extra duplicate rows
-- Purpose: Measure the extent of exact duplicate records.
SELECT
    COUNT(*) AS duplicate_groups,
    SUM(occurrence_count) AS total_rows_in_duplicate_groups,
    SUM(occurrence_count - 1) AS extra_duplicate_rows
FROM (
    SELECT COUNT(*) AS occurrence_count
    FROM raw_online_retail
    GROUP BY
        invoice_no,
        stock_code,
        description,
        quantity,
        invoice_date,
        unit_price,
        customer_id,
        country
    HAVING COUNT(*) > 1
) AS duplicate_summary;

-- Query 13: Validate UnitPrice including negative numbers
-- Purpose: Check whether all UnitPrice values follow
-- a valid numeric format, including negative values.
SELECT
    COUNT(*) FILTER (
        WHERE unit_price !~ '^-?[0-9]+(\.[0-9]+)?$'
    ) AS invalid_unit_price_records

FROM raw_online_retail;

-- Query 14: Check InvoiceDate format
-- Purpose: Identify records that do not follow
-- the expected date and time format.
SELECT
    COUNT(*) AS invalid_date_records
FROM raw_online_retail
WHERE invoice_date !~ '^[0-9]{1,2}/[0-9]{1,2}/[0-9]{4} [0-9]{1,2}:[0-9]{2}$';

-- Query 15: Check the date range
-- Purpose: Convert InvoiceDate from TEXT to TIMESTAMP
-- and identify the earliest and latest transactions.
SELECT
    MIN(
        TO_TIMESTAMP(invoice_date, 'FMMM/FMDD/YYYY FMHH24:MI')
    ) AS earliest_invoice_date,

    MAX(
        TO_TIMESTAMP(invoice_date, 'FMMM/FMDD/YYYY FMHH24:MI')
    ) AS latest_invoice_date

FROM raw_online_retail;

-- Query 16: Correct date-format comparison
-- Purpose: Compare original dates with converted dates
-- while preserving two-digit minutes.
WITH converted_dates AS (
    SELECT
        invoice_date,

        TO_TIMESTAMP(
            invoice_date,
            'FMMM/FMDD/YYYY FMHH24:MI'
        ) AS converted_date
    FROM raw_online_retail
)
SELECT
    COUNT(*) AS total_records_checked,

    COUNT(*) FILTER (
        WHERE TO_CHAR(
            converted_date,
            'FMMM/FMDD/YYYY FMHH24:MI'
        ) <> invoice_date
    ) AS mismatched_records
FROM converted_dates;

-- Query 17: Check quantity distribution
-- Purpose: Count positive, negative, and zero quantities.
-- This helps us understand sales and return-related records.
SELECT
    COUNT(*) AS total_records,
    COUNT(*) FILTER (
        WHERE CAST(quantity AS INTEGER) > 0
    ) AS positive_quantity_records,
    COUNT(*) FILTER (
        WHERE CAST(quantity AS INTEGER) < 0
    ) AS negative_quantity_records,
    COUNT(*) FILTER (
        WHERE CAST(quantity AS INTEGER) = 0
    ) AS zero_quantity_records
FROM raw_online_retail;



