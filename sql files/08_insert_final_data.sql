-- Q1: Insert unique customers
-- Purpose: Populate the customers table with unique CustomerIDs
INSERT INTO customers (customer_id)
SELECT DISTINCT
    TRIM(customer_id)::INTEGER
FROM raw_online_retail
WHERE NULLIF(TRIM(customer_id), '') IS NOT NULL;

SELECT COUNT(*) AS total_customers
FROM customers;

-- Q2: Insert unique products
-- Purpose: Populate the products table with unique StockCodes.
INSERT INTO products (stock_code, description)
SELECT
    stock_code,
    description
FROM (
    SELECT
        TRIM(stock_code) AS stock_code,
        NULLIF(TRIM(description), '') AS description,
        COUNT(*) AS description_count,
        ROW_NUMBER() OVER (
            PARTITION BY TRIM(stock_code)
            ORDER BY
                COUNT(*) DESC,
                NULLIF(TRIM(description), '') ASC NULLS LAST
        ) AS row_num
    FROM raw_online_retail
    GROUP BY
        TRIM(stock_code),
        NULLIF(TRIM(description), '')
) AS product_descriptions
WHERE row_num = 1;

SELECT COUNT(*) AS total_products
FROM products;

-- Q3: Insert unique orders
-- Purpose: Populate the orders table with invoice-level information.
INSERT INTO orders (
    invoice_no,
    invoice_date,
    customer_id,
    country
)
SELECT
    TRIM(invoice_no) AS invoice_no,
    MIN(
        TO_TIMESTAMP(
            invoice_date,
            'FMMM/FMDD/YYYY FMHH24:MI'
        )
    ) AS invoice_date,
    MAX(NULLIF(TRIM(customer_id), '')::INTEGER) AS customer_id,
    MAX(TRIM(country)) AS country
FROM raw_online_retail
GROUP BY TRIM(invoice_no);

SELECT COUNT(*) AS total_orders
FROM orders;

-- Q4: Insert order items
-- Purpose: Populate order_items with individual product transactions.
INSERT INTO order_items (
    invoice_no,
    stock_code,
    quantity,
    unit_price
)
SELECT
    TRIM(invoice_no),
    TRIM(stock_code),
    quantity::INTEGER,
    unit_price::NUMERIC(10, 2)
FROM raw_online_retail;

SELECT COUNT(*) AS total_order_items
FROM order_items;

-- Q5: Validate final table record counts
-- Purpose: Check the number of records in all four final tables.
SELECT 'customers' AS table_name, COUNT(*) AS total_records
FROM customers

UNION ALL

SELECT 'products', COUNT(*)
FROM products

UNION ALL

SELECT 'orders', COUNT(*)
FROM orders

UNION ALL

SELECT 'order_items', COUNT(*)
FROM order_items;

-- Q6: Check missing CustomerIDs in orders
-- Purpose: Identify orders that do not have a CustomerID.
SELECT
    COUNT(*) AS orders_with_missing_customer_id
FROM orders
WHERE customer_id IS NULL;

-- Q7: Validate customer foreign-key relationships
-- Purpose: Identify orders referencing CustomerIDs
-- that do not exist in the customers table.
SELECT
    COUNT(*) AS invalid_customer_references
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE o.customer_id IS NOT NULL
  AND c.customer_id IS NULL;

-- Q8: Validate product foreign-key relationships
-- Purpose: Identify order items referencing StockCodes
-- that do not exist in the products table.
SELECT
    COUNT(*) AS invalid_product_references
FROM order_items oi
LEFT JOIN products p
    ON oi.stock_code = p.stock_code
WHERE p.stock_code IS NULL;

-- Q9: Validate order foreign-key relationships
-- Purpose: Identify order items referencing invoices
-- that do not exist in the orders table.
SELECT
    COUNT(*) AS invalid_order_references
FROM order_items oi
LEFT JOIN orders o
    ON oi.invoice_no = o.invoice_no
WHERE o.invoice_no IS NULL;

-- Q10: Check missing values in order_items
-- Purpose: Identify missing values in important transaction columns.
SELECT
    COUNT(*) FILTER (
        WHERE invoice_no IS NULL
    ) AS missing_invoice_no,

    COUNT(*) FILTER (
        WHERE stock_code IS NULL
    ) AS missing_stock_code,

    COUNT(*) FILTER (
        WHERE quantity IS NULL
    ) AS missing_quantity,

    COUNT(*) FILTER (
        WHERE unit_price IS NULL
    ) AS missing_unit_price

FROM order_items;

-- Q11: Check missing values in orders
-- Purpose: Identify missing values in important order columns.
SELECT
    COUNT(*) FILTER (
        WHERE invoice_no IS NULL
    ) AS missing_invoice_no,

    COUNT(*) FILTER (
        WHERE invoice_date IS NULL
    ) AS missing_invoice_date,

    COUNT(*) FILTER (
        WHERE customer_id IS NULL
    ) AS missing_customer_id,

    COUNT(*) FILTER (
        WHERE country IS NULL
    ) AS missing_country

FROM orders;

-- Q12: Check missing product descriptions
-- Purpose: Identify products without a description.
SELECT
    COUNT(*) FILTER (
        WHERE description IS NULL
    ) AS missing_descriptions,

    COUNT(*) FILTER (
        WHERE TRIM(description) = ''
    ) AS blank_descriptions
FROM products;

-- Q13: Check missing CustomerIDs
-- Purpose: Verify that the customers table contains no NULL IDs.
SELECT
    COUNT(*) AS missing_customer_ids
FROM customers
WHERE customer_id IS NULL;

-- Q14: Check duplicate CustomerIDs
-- Purpose: Verify that each customer appears only once.
SELECT
    customer_id,
    COUNT(*) AS occurrence_count
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Q15: Check duplicate StockCodes
-- Purpose: Verify that each product StockCode appears only once.
SELECT
    stock_code,
    COUNT(*) AS occurrence_count
FROM products
GROUP BY stock_code
HAVING COUNT(*) > 1;

-- Q16: Check duplicate invoice numbers
-- Purpose: Verify that each invoice number appears only once.
SELECT
    invoice_no,
    COUNT(*) AS occurrence_count
FROM orders
GROUP BY invoice_no
HAVING COUNT(*) > 1;

-- Q17: Check duplicate order item IDs
-- Purpose: Verify that every order item has a unique ID.
SELECT
    order_item_id,
    COUNT(*) AS occurrence_count
FROM order_items
GROUP BY order_item_id
HAVING COUNT(*) > 1;

-- Q18: Check repeated invoice and product combinations
-- Purpose: Identify repeated StockCodes within the same invoice.
SELECT
    invoice_no,
    stock_code,
    COUNT(*) AS occurrence_count
FROM order_items
GROUP BY
    invoice_no,
    stock_code
HAVING COUNT(*) > 1
ORDER BY occurrence_count DESC
LIMIT 20;

-- Q19: Investigate repeated invoice and product combination
-- Purpose: Examine all transaction records for invoice 555524
SELECT
    order_item_id,
    invoice_no,
    stock_code,
    quantity,
    unit_price,
    quantity * unit_price AS line_amount
FROM order_items
WHERE invoice_no = '555524'
  AND stock_code = '22698'
ORDER BY order_item_id;

-- Q20: Verify repeated transactions in the raw staging table
-- Purpose: Compare the original records for invoice 555524
-- and StockCode 22698.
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
WHERE TRIM(invoice_no) = '555524'
  AND TRIM(stock_code) = '22698'
ORDER BY TO_TIMESTAMP(invoice_date, 'FMMM/FMDD/YYYY FMHH24:MI');

-- Q21: Calculate exact duplicates for a specific invoice and product
-- Purpose: Measure the duplicate impact for invoice 555524
-- and StockCode 22698.
SELECT
    COUNT(*) AS duplicate_groups,
    SUM(record_count) AS total_records,
    SUM(record_count - 1) AS extra_duplicate_rows
FROM (
    SELECT
        invoice_no,
        stock_code,
        description,
        quantity,
        invoice_date,
        unit_price,
        customer_id,
        country,
        COUNT(*) AS record_count
    FROM raw_online_retail
    WHERE TRIM(invoice_no) = '555524'
      AND TRIM(stock_code) = '22698'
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
) AS duplicate_check;

-- Q22: Identify repeated order-item combinations
-- Purpose: Find repeated combinations of invoice number,
-- StockCode, quantity, and UnitPrice in order_items.
SELECT
    invoice_no,
    stock_code,
    quantity,
    unit_price,
    COUNT(*) AS occurrence_count
FROM order_items
GROUP BY
    invoice_no,
    stock_code,
    quantity,
    unit_price
HAVING COUNT(*) > 1
ORDER BY occurrence_count DESC
LIMIT 20;

-- Q23: Identify repeated combinations with different source details
-- Purpose: Check whether repeated order-item combinations
-- have differences in their original transaction details.
SELECT
    TRIM(invoice_no) AS invoice_no,
    TRIM(stock_code) AS stock_code,
    quantity::INTEGER AS quantity,
    unit_price::NUMERIC(10, 2) AS unit_price,
    COUNT(*) AS total_records,
    COUNT(DISTINCT ROW(
        COALESCE(NULLIF(TRIM(description), ''), '[MISSING]'),
        TRIM(invoice_date),
        COALESCE(NULLIF(TRIM(customer_id), ''), '[MISSING]'),
        TRIM(country)
    )) AS distinct_source_details
FROM raw_online_retail
GROUP BY
    TRIM(invoice_no),
    TRIM(stock_code),
    quantity::INTEGER,
    unit_price::NUMERIC(10, 2)
HAVING COUNT(*) > 1
   AND COUNT(DISTINCT ROW(
        COALESCE(NULLIF(TRIM(description), ''), '[MISSING]'),
        TRIM(invoice_date),
        COALESCE(NULLIF(TRIM(customer_id), ''), '[MISSING]'),
        TRIM(country)
   )) > 1
ORDER BY total_records DESC
LIMIT 20;

-- Q24: Inspect repeated combinations with different source details
-- Purpose: Identify which original fields differ in the three
-- combinations.
SELECT *
FROM raw_online_retail
WHERE
    (TRIM(invoice_no) = '554084'
     AND TRIM(stock_code) = '23298')
    OR
    (TRIM(invoice_no) = '567183'
     AND TRIM(stock_code) = '22659')
    OR
    (TRIM(invoice_no) = '575335'
     AND TRIM(stock_code) = '23203')
ORDER BY invoice_no, stock_code;

-- Q25: Identify invoice and product combinations with multiple descriptions
-- Purpose: Find cases where the same product has different descriptions
-- within the same invoice.
SELECT
    TRIM(invoice_no) AS invoice_no,
    TRIM(stock_code) AS stock_code,
    COUNT(DISTINCT NULLIF(TRIM(description), ''))
        AS distinct_descriptions,
    STRING_AGG(
        DISTINCT NULLIF(TRIM(description), ''),
        ' | '
        ORDER BY NULLIF(TRIM(description), '')
    ) AS descriptions
FROM raw_online_retail
GROUP BY
    TRIM(invoice_no),
    TRIM(stock_code)
HAVING COUNT(DISTINCT NULLIF(TRIM(description), '')) > 1
ORDER BY distinct_descriptions DESC, invoice_no
LIMIT 20;

-- Q26: Count repeated invoice and product combinations
-- Purpose: Measure how frequently the same product appears
-- more than once within an invoice.
SELECT
    COUNT(*) AS repeated_combinations,
    SUM(occurrence_count) AS total_records,
    SUM(occurrence_count - 1) AS additional_occurrences
FROM (
    SELECT
        invoice_no,
        stock_code,
        COUNT(*) AS occurrence_count
    FROM order_items
    GROUP BY invoice_no, stock_code
    HAVING COUNT(*) > 1
) AS repeated_items;

-- Q27: Classify repeated combinations by occurrence count
-- Purpose: Understand how frequently invoice-product combinations repeat.
SELECT
    occurrence_count,
    COUNT(*) AS number_of_combinations
FROM (
    SELECT
        invoice_no,
        stock_code,
        COUNT(*) AS occurrence_count
    FROM order_items
    GROUP BY
        invoice_no,
        stock_code
    HAVING COUNT(*) > 1
) AS repeated_items
GROUP BY occurrence_count
ORDER BY occurrence_count;

-- Q28: Count exact duplicate groups in the raw dataset
-- Purpose: Compare exact duplicate groups with repeated
-- invoice-product combinations.
SELECT
    COUNT(*) AS exact_duplicate_groups,
    SUM(record_count) AS records_in_duplicate_groups,
    SUM(record_count - 1) AS extra_duplicate_rows
FROM (
    SELECT
        invoice_no,
        stock_code,
        description,
        quantity,
        invoice_date,
        unit_price,
        customer_id,
        country,
        COUNT(*) AS record_count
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
) AS exact_duplicates;

