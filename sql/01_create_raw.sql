-- 01_create_raw.sql
-- Purpose: create the raw layer and load the source file as-is.
-- Environment: PostgreSQL 19, port 5433, database "ecommerce".

CREATE SCHEMA IF NOT EXISTS raw;

-- All columns are TEXT on purpose: the raw layer keeps the data exactly
-- as delivered. Type conversion and cleaning happen in the next layer.
CREATE TABLE IF NOT EXISTS raw.purchases (
    order_date    TEXT,
    unit_price    TEXT,
    quantity      TEXT,
    ship_state    TEXT,
    title         TEXT,
    product_code  TEXT,
    category      TEXT,
    response_id   TEXT
);

-- Load (run in psql, not pgAdmin):
-- \copy raw.purchases (order_date, unit_price, quantity, ship_state, title, product_code, category, response_id) FROM 'C:/data/amazon-purchases.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
-- Result: COPY 1850717 (matches the published total of 1,850,717 purchases)