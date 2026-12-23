-- Query 18: Check cancellation invoice patterns
-- Purpose: Compare negative quantity records with
-- invoice numbers beginning with C.
SELECT
    COUNT(*) AS total_negative_quantity_records,
    COUNT(*) FILTER (
        WHERE UPPER(BTRIM(invoice_no)) LIKE 'C%'
    ) AS cancellation_invoice_records,
    COUNT(*) FILTER (
        WHERE UPPER(BTRIM(invoice_no)) NOT LIKE 'C%'
    ) AS other_invoice_records
FROM raw_online_retail
WHERE CAST(quantity AS INTEGER) < 0;

-- Query 19: Inspect negative quantities without C invoices
-- Purpose: Understand negative quantity records
-- whose invoice numbers do not start with C.
SELECT
    invoice_no,
    stock_code,
    description,
    quantity,
    invoice_date,
    unit_price,
    customer_id,
    country
FROM raw_online_retail
WHERE CAST(quantity AS INTEGER) < 0
  AND UPPER(BTRIM(invoice_no)) NOT LIKE 'C%'
LIMIT 10;

-- Query 20: Check price distribution of negative quantities
-- Purpose: Identify negative quantity records with
-- zero and non-zero unit prices.
SELECT
    COUNT(*) AS total_records,
    COUNT(*) FILTER (
        WHERE CAST(unit_price AS NUMERIC) = 0
    ) AS zero_price_records,
    COUNT(*) FILTER (
        WHERE CAST(unit_price AS NUMERIC) <> 0
    ) AS non_zero_price_records

FROM raw_online_retail
WHERE CAST(quantity AS INTEGER) < 0
  AND UPPER(BTRIM(invoice_no)) NOT LIKE 'C%';
  
-- Query 21: Check zero-price record descriptions
-- Purpose: Understand the data quality of records
-- where UnitPrice is zero.
SELECT
    COUNT(*) AS total_zero_price_records,
    COUNT(*) FILTER (
        WHERE description IS NULL
           OR BTRIM(description) = ''
    ) AS missing_description_records,
    COUNT(*) FILTER (
        WHERE description IS NOT NULL
          AND BTRIM(description) <> ''
    ) AS available_description_records
FROM raw_online_retail
WHERE CAST(unit_price AS NUMERIC) = 0;

-- Query 22: Check invoice types
-- Purpose: Count distinct invoices and identify
-- cancellation invoices.
SELECT
    COUNT(DISTINCT invoice_no) AS total_distinct_invoices,
    COUNT(DISTINCT invoice_no) FILTER (
        WHERE UPPER(BTRIM(invoice_no)) LIKE 'C%'
    ) AS cancellation_invoices,
    COUNT(DISTINCT invoice_no) FILTER (
        WHERE UPPER(BTRIM(invoice_no)) NOT LIKE 'C%'
    ) AS regular_invoices
FROM raw_online_retail;

-- Query 23: Count distinct customers by country
-- Purpose: Identify countries with the highest number
-- of unique customers.
SELECT
    country,
    COUNT(DISTINCT customer_id) AS total_customers
FROM raw_online_retail
WHERE customer_id IS NOT NULL
  AND BTRIM(customer_id) <> ''
GROUP BY country
ORDER BY total_customers DESC
LIMIT 10;

-- Query 24: Count distinct products
-- Purpose: Identify the number of unique product codes
-- available in the raw dataset.
SELECT
    COUNT(DISTINCT stock_code) AS total_distinct_products
FROM raw_online_retail
WHERE stock_code IS NOT NULL
  AND BTRIM(stock_code) <> '';

-- Query 25: Identify product codes with multiple descriptions
-- Purpose: Find StockCodes associated with more than
-- one distinct non-empty product description.
SELECT
    stock_code,
    COUNT(DISTINCT BTRIM(description)) AS description_count
FROM raw_online_retail
WHERE stock_code IS NOT NULL
  AND BTRIM(stock_code) <> ''
  AND description IS NOT NULL
  AND BTRIM(description) <> ''
GROUP BY stock_code
HAVING COUNT(DISTINCT BTRIM(description)) > 1
ORDER BY description_count DESC, stock_code;

-- Query 26: Check invoice date consistency
-- Purpose: Identify invoices associated with more than one invoice date.
SELECT
    invoice_no,
    COUNT(DISTINCT invoice_date) AS different_invoice_dates
FROM raw_online_retail
GROUP BY invoice_no
HAVING COUNT(DISTINCT invoice_date) > 1
ORDER BY different_invoice_dates DESC;

-- Query 27: Check whether invoices have multiple calendar dates
-- Purpose: Confirm whether invoice date variations are limited
-- to different times on the same day.
SELECT
    invoice_no,
    COUNT(
        DISTINCT TO_TIMESTAMP(
            invoice_date,
            'FMMM/FMDD/YYYY FMHH24:MI'
        )::DATE
    ) AS different_calendar_dates
FROM raw_online_retail
GROUP BY invoice_no
HAVING COUNT(
    DISTINCT TO_TIMESTAMP(
        invoice_date,
        'FMMM/FMDD/YYYY FMHH24:MI'
    )::DATE
) > 1
ORDER BY invoice_no;

-- Query 28: Check customer consistency within invoices
-- Purpose: Identify invoices associated with multiple CustomerIDs.
-- Missing CustomerIDs are excluded from the distinct count.
SELECT
    invoice_no,
    COUNT(DISTINCT BTRIM(customer_id)) AS different_customer_ids
FROM raw_online_retail
WHERE customer_id IS NOT NULL
  AND BTRIM(customer_id) <> ''
GROUP BY invoice_no
HAVING COUNT(DISTINCT BTRIM(customer_id)) > 1
ORDER BY different_customer_ids DESC, invoice_no;

-- Query 29: Check country consistency within invoices
-- Purpose: Identify invoices associated with multiple countries.
SELECT
    invoice_no,
    COUNT(DISTINCT BTRIM(country)) AS different_countries
FROM raw_online_retail
WHERE country IS NOT NULL
  AND BTRIM(country) <> ''
GROUP BY invoice_no
HAVING COUNT(DISTINCT BTRIM(country)) > 1
ORDER BY different_countries DESC, invoice_no;

-- Query 30: Check whether customers are associated with multiple countries
-- Purpose: Identify CustomerIDs appearing in more than one country.
SELECT
    customer_id,
    COUNT(DISTINCT BTRIM(country)) AS different_countries
FROM raw_online_retail
WHERE customer_id IS NOT NULL
  AND BTRIM(customer_id) <> ''
  AND country IS NOT NULL
  AND BTRIM(country) <> ''
GROUP BY customer_id
HAVING COUNT(DISTINCT BTRIM(country)) > 1
ORDER BY different_countries DESC, customer_id;












