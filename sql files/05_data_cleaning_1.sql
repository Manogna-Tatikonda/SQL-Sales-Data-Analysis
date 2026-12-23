-- Q1: Identify exact duplicate records in the raw dataset
-- Purpose: Find rows where all eight original columns are identical
SELECT
    invoice_no,
    stock_code,
    description,
    quantity,
    invoice_date,
    unit_price,
    customer_id,
    country,
    COUNT(*) AS occurence_count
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
ORDER BY occurence_count DESC;

-- Q2: Calculate the impact of exact duplicate records
-- Purpose: Find duplicate groups, total duplicate rows,
-- and extra rows beyond the first occurrence
with duplicate_records as(
     select
     invoice_no,
     stock_code,
     description,
     quantity,
     invoice_date,
     unit_price,
     customer_id,
     country,
     count(*) as occurence_count
from raw_online_retail
group by
     invoice_no,
     stock_code,
     description,
     quantity,
     invoice_date,
     unit_price,
     customer_id,
     country
having count(*) > 1
)
SELECT
    COUNT(*) AS duplicate_groups,
    SUM(occurence_count) AS total_rows_in_duplicate_groups,
    SUM(occurence_count - 1) AS extra_duplicate_rows
FROM duplicate_records;

-- Q3: Identify the top 10 invoices with the highest extra duplicate rows
-- Purpose: Find the 10 invoices containing the greatest number
-- of extra duplicate transaction rows.
WITH top10_invoices AS (
    SELECT
        invoice_no,
        stock_code,
        description,
        quantity,
        invoice_date,
        unit_price,
        customer_id,
        country,
        COUNT(*) AS occurence_count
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
)
SELECT
    invoice_no,
    SUM(occurence_count - 1) AS extra_duplicate_rows
FROM top10_invoices
GROUP BY invoice_no
ORDER BY extra_duplicate_rows DESC
LIMIT 10;

-- Q4: Calculate records remaining after removing extra duplicate rows
-- Purpose: Determine how many records would remain after removing
-- only the extra occurrences of exact duplicate transactions.
WITH duplicate_records AS (
    SELECT
        invoice_no,
        stock_code,
        description,
        quantity,
        invoice_date,
        unit_price,
        customer_id,
        country,
        COUNT(*) AS occurence_count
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
)
SELECT
    (SELECT COUNT(*) FROM raw_online_retail) AS total_original_records,
    SUM(occurence_count - 1) AS extra_duplicate_rows,
    (SELECT COUNT(*) FROM raw_online_retail)
        - SUM(occurence_count - 1) AS records_after_duplicate_removal
FROM duplicate_records;

-- Q5: Compare duplicate percentages by quantity type
-- Purpose: Understand which quantity category has the highest
-- percentage of extra duplicate transaction records.
WITH duplicate_records AS (
    SELECT
        invoice_no,
        stock_code,
        description,
        quantity,
        invoice_date,
        unit_price,
        customer_id,
        country,
        COUNT(*) AS occurence_count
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
),
duplicate_summary AS (
    SELECT
        CASE
            WHEN quantity::INTEGER > 0 THEN 'Positive'
            WHEN quantity::INTEGER < 0 THEN 'Negative'
            ELSE 'Zero'
        END AS quantity_type,
        SUM(occurence_count - 1) AS extra_duplicate_rows
    FROM duplicate_records
    GROUP BY
        CASE
            WHEN quantity::INTEGER > 0 THEN 'Positive'
            WHEN quantity::INTEGER < 0 THEN 'Negative'
            ELSE 'Zero'
        END
),
quantity_summary AS (
    SELECT
        CASE
            WHEN quantity::INTEGER > 0 THEN 'Positive'
            WHEN quantity::INTEGER < 0 THEN 'Negative'
            ELSE 'Zero'
        END AS quantity_type,
        COUNT(*) AS total_records
    FROM raw_online_retail
    GROUP BY
        CASE
            WHEN quantity::INTEGER > 0 THEN 'Positive'
            WHEN quantity::INTEGER < 0 THEN 'Negative'
            ELSE 'Zero'
        END
)
SELECT
    qs.quantity_type,
    qs.total_records,
    COALESCE(ds.extra_duplicate_rows, 0) AS extra_duplicate_rows,
    ROUND(
        COALESCE(ds.extra_duplicate_rows, 0)::NUMERIC
        / qs.total_records * 100,
        2
    ) AS duplicate_percentage
FROM quantity_summary qs
LEFT JOIN duplicate_summary ds
    ON qs.quantity_type = ds.quantity_type
ORDER BY duplicate_percentage DESC;

-- Q6: Compare duplicate percentages by UnitPrice category
-- Purpose: Understand which UnitPrice category has the highest
-- percentage of extra duplicate transaction records.
WITH duplicate_records AS (
    SELECT
        invoice_no,
        stock_code,
        description,
        quantity,
        invoice_date,
        unit_price,
        customer_id,
        country,
        COUNT(*) AS occurence_count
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
),
duplicate_summary AS (
    SELECT
        CASE
            WHEN unit_price::NUMERIC > 0 THEN 'Positive'
            WHEN unit_price::NUMERIC < 0 THEN 'Negative'
            ELSE 'Zero'
        END AS price_type,
        SUM(occurence_count - 1) AS extra_duplicate_rows
    FROM duplicate_records
    GROUP BY
        CASE
            WHEN unit_price::NUMERIC > 0 THEN 'Positive'
            WHEN unit_price::NUMERIC < 0 THEN 'Negative'
            ELSE 'Zero'
        END
),
price_summary AS (
    SELECT
        CASE
            WHEN unit_price::NUMERIC > 0 THEN 'Positive'
            WHEN unit_price::NUMERIC < 0 THEN 'Negative'
            ELSE 'Zero'
        END AS price_type,
        COUNT(*) AS total_records
    FROM raw_online_retail
    GROUP BY
        CASE
            WHEN unit_price::NUMERIC > 0 THEN 'Positive'
            WHEN unit_price::NUMERIC < 0 THEN 'Negative'
            ELSE 'Zero'
        END
)
SELECT
    ps.price_type,
    ps.total_records,
    COALESCE(ds.extra_duplicate_rows, 0) AS extra_duplicate_rows,
    ROUND(
        COALESCE(ds.extra_duplicate_rows, 0)::NUMERIC
        / ps.total_records * 100,
        2
    ) AS duplicate_percentage
FROM price_summary ps
LEFT JOIN duplicate_summary ds
    ON ps.price_type = ds.price_type
ORDER BY duplicate_percentage DESC;

