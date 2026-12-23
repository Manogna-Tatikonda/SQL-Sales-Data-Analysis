-- 1. Customers table
-- Stores unique customer IDs.

CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY
);

-- 2. Products table
-- Stores unique StockCodes and product descriptions.

CREATE TABLE products (
    stock_code TEXT PRIMARY KEY,
    description TEXT
);


-- 3. Orders table
-- Stores invoice-level information.

CREATE TABLE orders (
    invoice_no TEXT PRIMARY KEY,
    invoice_date TIMESTAMP NOT NULL,
    customer_id INTEGER,
    country TEXT NOT NULL,

    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);


-- 4. Order Items table
-- Stores individual products and quantities in each invoice.

CREATE TABLE order_items (
    order_item_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    invoice_no TEXT NOT NULL,
    stock_code TEXT NOT NULL,
    quantity INTEGER NOT NULL,
    unit_price NUMERIC(10, 2) NOT NULL,

    FOREIGN KEY (invoice_no)
        REFERENCES orders(invoice_no),

    FOREIGN KEY (stock_code)
        REFERENCES products(stock_code)
);

-- Purpose: Verify that all four final tables exist.
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_name IN (
      'customers',
      'products',
      'orders',
      'order_items'
  )
ORDER BY table_name;



