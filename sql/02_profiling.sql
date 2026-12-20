-- 02_profiling.sql
-- Purpose: first look at raw.purchases before any cleaning.
-- Each query is followed by its result, recorded on 2026-12-20.

-- 1) Row count, distinct customers, date range
SELECT COUNT(*)                    AS total_rows,
       COUNT(DISTINCT response_id) AS customers,
       MIN(order_date)             AS first_date,
       MAX(order_date)             AS last_date
FROM raw.purchases;
-- Result: 1,850,717 rows | 5,027 customers | 2018-01-01 to 2024-08-15

-- 2) Missing values per column (empty strings and spaces count as missing)
SELECT
  COUNT(*) FILTER (WHERE NULLIF(TRIM(order_date),'')  IS NULL) AS null_date,
  COUNT(*) FILTER (WHERE NULLIF(TRIM(unit_price),'')  IS NULL) AS null_price,
  COUNT(*) FILTER (WHERE NULLIF(TRIM(quantity),'')    IS NULL) AS null_qty,
  COUNT(*) FILTER (WHERE NULLIF(TRIM(ship_state),'')  IS NULL) AS null_state,
  COUNT(*) FILTER (WHERE NULLIF(TRIM(title),'')       IS NULL) AS null_title,
  COUNT(*) FILTER (WHERE NULLIF(TRIM(category),'')    IS NULL) AS null_category,
  COUNT(*) FILTER (WHERE NULLIF(TRIM(response_id),'') IS NULL) AS null_customer
FROM raw.purchases;
-- Result: date 0 | price 0 | qty 0 | state 87,812 | title 89,740 | category 89,458 | customer 0

-- 3) Sample rows
SELECT * FROM raw.purchases LIMIT 10;
-- Result: columns load in the right place; quantity is stored as "1.0"

-- 4) Rows and customers per year
SELECT LEFT(order_date, 4)          AS year,
       COUNT(*)                     AS rows,
       COUNT(DISTINCT response_id)  AS customers
FROM raw.purchases
GROUP BY 1
ORDER BY 1;
-- Result: 2018-2022 complete (4,281 to 4,868 customers per year);
-- 2023 partial (39,923 rows, 2,173 customers); 2024 has 1 row.
-- Year totals add up to 1,850,717.

-- 5) Overlap of missing title and category, with spend
SELECT
  (NULLIF(TRIM(title),'')    IS NULL) AS title_missing,
  (NULLIF(TRIM(category),'') IS NULL) AS category_missing,
  COUNT(*)                            AS rows,
  ROUND(SUM(unit_price::numeric * quantity::numeric), 2) AS total_spend
FROM raw.purchases
GROUP BY 1, 2
ORDER BY 1, 2;
-- Result: both missing in 88,832 rows ($2,304,961.48 = 5.2% of spend).
-- All prices and quantities converted to numeric without error.

-- 6) Monthly activity from Oct 2022 (where does the data taper off?)
SELECT LEFT(order_date, 7)          AS month,
       COUNT(*)                     AS rows,
       COUNT(DISTINCT response_id)  AS customers
FROM raw.purchases
WHERE order_date >= '2022-10-01'
GROUP BY 1
ORDER BY 1;
-- Result: Nov 2022 = 3,723 customers; Dec 2022 = 2,790 (drop in peak season);
-- Jan-Mar 2023 = 1,900 to 1,247; after that, 1 customer in scattered months.
-- Last complete month: November 2022.

-- 7) The single 2024 row
SELECT * FROM raw.purchases WHERE order_date >= '2024-01-01';
-- Result: 2024-08-15, $1.84 protection plan, one late participant.

-- 8) Random sample of rows with no title and no category
SELECT order_date, unit_price, quantity, product_code
FROM raw.purchases
WHERE NULLIF(TRIM(title),'') IS NULL
  AND NULLIF(TRIM(category),'') IS NULL
ORDER BY random()
LIMIT 15;
-- Result: all codes start with "B0" (regular Amazon products, not books);
-- normal prices. Likely products whose listings were later removed.