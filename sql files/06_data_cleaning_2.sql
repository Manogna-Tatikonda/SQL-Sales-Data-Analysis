-- Q7: Compare duplicate percentages by CustomerID status and quantity type
-- Purpose: Understand how duplicate records are distributed across
-- missing/available CustomerIDs and positive/negative/zero quantities.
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
),
duplicate_summary AS (
    SELECT
        CASE
            WHEN customer_id IS NULL THEN 'Missing'
            ELSE 'Available'
        END AS customer_id_status,
        CASE
            WHEN quantity::INTEGER > 0 THEN 'Positive'
            WHEN quantity::INTEGER < 0 THEN 'Negative'
            ELSE 'Zero'
        END AS quantity_type,
        SUM(occurrence_count - 1) AS extra_duplicate_rows
    FROM duplicate_records
    GROUP BY
        CASE
            WHEN customer_id IS NULL THEN 'Missing'
            ELSE 'Available'
        END,
        CASE
            WHEN quantity::INTEGER > 0 THEN 'Positive'
            WHEN quantity::INTEGER < 0 THEN 'Negative'
            ELSE 'Zero'
        END
),
record_summary AS (
    SELECT
        CASE
            WHEN customer_id IS NULL THEN 'Missing'
            ELSE 'Available'
        END AS customer_id_status,
        CASE
            WHEN quantity::INTEGER > 0 THEN 'Positive'
            WHEN quantity::INTEGER < 0 THEN 'Negative'
            ELSE 'Zero'
        END AS quantity_type,
        COUNT(*) AS total_records
    FROM raw_online_retail
    GROUP BY
        CASE
            WHEN customer_id IS NULL THEN 'Missing'
            ELSE 'Available'
        END,
        CASE
            WHEN quantity::INTEGER > 0 THEN 'Positive'
            WHEN quantity::INTEGER < 0 THEN 'Negative'
            ELSE 'Zero'
        END
)
SELECT
    rs.customer_id_status,
    rs.quantity_type,
    rs.total_records,
    COALESCE(ds.extra_duplicate_rows, 0) AS extra_duplicate_rows,
    ROUND(
        COALESCE(ds.extra_duplicate_rows, 0)::NUMERIC
        / rs.total_records * 100,
        2
    ) AS duplicate_percentage
FROM record_summary rs
LEFT JOIN duplicate_summary ds
    ON rs.customer_id_status = ds.customer_id_status
    AND rs.quantity_type = ds.quantity_type
ORDER BY duplicate_percentage DESC;

-- Q8: Analyze duplicate records by StockCode and invoice type
-- Purpose: Identify products with the highest number of exact
-- duplicate records in regular and cancellation invoices.
WITH classified_records AS (
    SELECT
        *,
        CASE
           WHEN UPPER(BTRIM(invoice_no)) LIKE 'C%' THEN 'Cancellation'
           ELSE 'Regular'
        END AS invoice_type
    FROM raw_online_retail
),
duplicate_groups AS (
    SELECT
        stock_code,
        invoice_type,
        invoice_no,
        description,
        quantity,
        invoice_date,
        unit_price,
        customer_id,
        country,
        COUNT(*) AS occurrence_count
    FROM classified_records
    GROUP BY
        stock_code,
        invoice_type,
        invoice_no,
        description,
        quantity,
        invoice_date,
        unit_price,
        customer_id,
        country
    HAVING COUNT(*) > 1
)

SELECT
    stock_code,
    invoice_type,
    COUNT(*) AS duplicate_groups,
    SUM(occurrence_count - 1) AS extra_duplicate_rows
FROM duplicate_groups
GROUP BY
    stock_code,
    invoice_type
ORDER BY
    extra_duplicate_rows DESC,
    duplicate_groups DESC;

-- Q9: Compare duplicate records by invoice type
-- Purpose: Compare exact duplicate records in regular and
-- cancellation invoices.
WITH classified_records AS (
    SELECT
        *,
          CASE
              WHEN UPPER(BTRIM(invoice_no)) LIKE 'C%' THEN 'Cancellation'
              ELSE 'Regular'
          END AS invoice_type
    FROM raw_online_retail
),

duplicate_groups AS (
    SELECT
        invoice_type,
        invoice_no,
        stock_code,
        description,
        quantity,
        invoice_date,
        unit_price,
        customer_id,
        country,
        COUNT(*) AS occurrence_count
    FROM classified_records
    GROUP BY
        invoice_type,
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

total_summary AS (
    SELECT
        invoice_type,
        COUNT(*) AS total_records
    FROM classified_records
    GROUP BY invoice_type
),

duplicate_summary AS (
    SELECT
        invoice_type,
        COUNT(*) AS duplicate_groups,
        SUM(occurrence_count - 1) AS extra_duplicate_rows
    FROM duplicate_groups
    GROUP BY invoice_type
)

SELECT
    ts.invoice_type,
    ts.total_records,
    COALESCE(ds.duplicate_groups, 0) AS duplicate_groups,
    COALESCE(ds.extra_duplicate_rows, 0) AS extra_duplicate_rows,

    ROUND(
        COALESCE(ds.extra_duplicate_rows, 0)::NUMERIC
        / ts.total_records * 100,
        2
    ) AS duplicate_percentage

FROM total_summary ts
LEFT JOIN duplicate_summary ds
    ON ts.invoice_type = ds.invoice_type
ORDER BY
    duplicate_percentage DESC;

-- Q10: Analyze missing CustomerIDs by invoice type
-- Purpose: Understand the distribution of missing CustomerIDs
-- in regular and cancellation invoices.
WITH classified_records AS (
    SELECT
        *,
        CASE
            WHEN invoice_no LIKE 'C%' THEN 'Cancellation'
            ELSE 'Regular'
        END AS invoice_type,

        CASE
            WHEN customer_id IS NULL OR TRIM(customer_id) = ''
                THEN 'Missing'
            ELSE 'Available'
        END AS customer_id_status

    FROM raw_online_retail
)

SELECT
    invoice_type,
    customer_id_status,
    COUNT(*) AS total_records,

    ROUND(
        COUNT(*)::NUMERIC
        / SUM(COUNT(*)) OVER (PARTITION BY invoice_type) * 100,
        2
    ) AS percentage_within_invoice_type

FROM classified_records
GROUP BY
    invoice_type,
    customer_id_status

ORDER BY
    invoice_type,
    customer_id_status;

-- Q11: Analyze negative UnitPrice records
-- Purpose: Inspect transactions containing negative UnitPrice values.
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
WHERE unit_price::NUMERIC < 0
ORDER BY TO_TIMESTAMP(invoice_date, 'FMMM/FMDD/YYYY FMHH24:MI');

-- Q12: Analyze special (non-numeric) StockCodes
-- Purpose: Identify StockCodes that may represent services,
-- charges, adjustments, or other non-standard items.
SELECT
    stock_code,
    COUNT(*) AS total_records,

    COUNT(DISTINCT NULLIF(TRIM(description), ''))
        AS distinct_descriptions,

    STRING_AGG(
        DISTINCT NULLIF(TRIM(description), ''),
        ' | '
        ORDER BY NULLIF(TRIM(description), '')
    ) AS descriptions,

    COUNT(*) FILTER (
        WHERE quantity::NUMERIC < 0
    ) AS negative_quantity_records,

    COUNT(*) FILTER (
        WHERE unit_price::NUMERIC = 0
    ) AS zero_price_records,

    COUNT(*) FILTER (
        WHERE unit_price::NUMERIC < 0
    ) AS negative_price_records

FROM raw_online_retail
WHERE stock_code !~ '^[0-9]+$'
GROUP BY stock_code
ORDER BY total_records DESC;

-- Q13: Final data-cleaning summary
-- Purpose: Summarize important data-quality issues before
-- creating the cleaned tables.
WITH duplicate_groups AS (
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
),

duplicate_summary AS (
    SELECT
        COUNT(*) AS duplicate_groups,
        SUM(occurrence_count) AS rows_in_duplicate_groups,
        SUM(occurrence_count - 1) AS extra_duplicate_rows
    FROM duplicate_groups
)

SELECT
    COUNT(*) AS total_records,

    COUNT(*) FILTER (
        WHERE description IS NULL OR TRIM(description) = ''
    ) AS missing_descriptions,

    COUNT(*) FILTER (
        WHERE customer_id IS NULL OR TRIM(customer_id) = ''
    ) AS missing_customer_ids,

    COUNT(*) FILTER (
        WHERE quantity::NUMERIC < 0
    ) AS negative_quantity_records,

    COUNT(*) FILTER (
        WHERE unit_price::NUMERIC = 0
    ) AS zero_price_records,

    COUNT(*) FILTER (
        WHERE unit_price::NUMERIC < 0
    ) AS negative_price_records,

    d.duplicate_groups,
    d.rows_in_duplicate_groups,
    d.extra_duplicate_rows

FROM raw_online_retail
CROSS JOIN duplicate_summary d
GROUP BY
    d.duplicate_groups,
    d.rows_in_duplicate_groups,
    d.extra_duplicate_rows;


	

