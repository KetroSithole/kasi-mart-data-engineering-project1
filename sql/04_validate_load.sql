/* =============================================================================
   04_validate_load.sql
   Purpose : Prove the load is complete and the keys are sound before any
             analysis is run. Every check returns PASS / FAIL (or INFO).
   ========================================================================== */

USE SCHEMA DE_PROJECT1.KASI_MART;

-- 1. Row counts (required by the brief) -------------------------------------
SELECT 'CUSTOMERS' AS table_name, COUNT(*) AS actual_rows, 50  AS expected_rows,
       IFF(COUNT(*) = 50,  'PASS', 'FAIL') AS status FROM CUSTOMERS
UNION ALL
SELECT 'PRODUCTS',  COUNT(*), 20,  IFF(COUNT(*) = 20,  'PASS', 'FAIL') FROM PRODUCTS
UNION ALL
SELECT 'ORDERS',    COUNT(*), 150, IFF(COUNT(*) = 150, 'PASS', 'FAIL') FROM ORDERS;

-- 2. Data-quality checks ----------------------------------------------------
-- Snowflake does not enforce PK/FK constraints, so check them here.
-- Expected result: every check = 0 and PASS, except the two INFO rows.
SELECT check_name, issue_count,
       CASE WHEN severity = 'INFO' THEN 'INFO'
            WHEN issue_count = 0   THEN 'PASS'
            ELSE 'FAIL' END AS status
FROM (
    SELECT 'Duplicate customer_id' AS check_name, 'ERROR' AS severity,
           COUNT(*) - COUNT(DISTINCT customer_id) AS issue_count FROM CUSTOMERS
    UNION ALL
    SELECT 'Duplicate product_id', 'ERROR',
           COUNT(*) - COUNT(DISTINCT product_id) FROM PRODUCTS
    UNION ALL
    SELECT 'Duplicate order_id', 'ERROR',
           COUNT(*) - COUNT(DISTINCT order_id) FROM ORDERS
    UNION ALL
    SELECT 'Orders with unknown customer_id', 'ERROR', COUNT(*)
    FROM ORDERS o LEFT JOIN CUSTOMERS c ON c.customer_id = o.customer_id
    WHERE c.customer_id IS NULL
    UNION ALL
    SELECT 'Orders with unknown product_id', 'ERROR', COUNT(*)
    FROM ORDERS o LEFT JOIN PRODUCTS p ON p.product_id = o.product_id
    WHERE p.product_id IS NULL
    UNION ALL
    SELECT 'Non-positive quantity', 'ERROR', COUNT(*) FROM ORDERS WHERE quantity <= 0
    UNION ALL
    SELECT 'Non-positive unit_price', 'ERROR', COUNT(*) FROM PRODUCTS WHERE unit_price <= 0
    UNION ALL
    -- INFO: source-data quirks, documented in docs/DATA_QUALITY.md
    SELECT 'Orders dated before customer signup', 'INFO', COUNT(*)
    FROM ORDERS o JOIN CUSTOMERS c ON c.customer_id = o.customer_id
    WHERE o.order_date < c.signup_date
    UNION ALL
    SELECT 'Customers with no orders', 'INFO', COUNT(*)
    FROM CUSTOMERS c
    WHERE NOT EXISTS (SELECT 1 FROM ORDERS o WHERE o.customer_id = c.customer_id)
)
ORDER BY severity, check_name;

-- 3. Profile: date ranges and totals (handy for the write-up) ---------------
SELECT
    MIN(o.order_date)                AS first_order_date,
    MAX(o.order_date)                AS last_order_date,
    COUNT(*)                         AS order_lines,
    SUM(o.quantity)                  AS units_sold,
    SUM(o.quantity * p.unit_price)   AS total_revenue
FROM ORDERS o
JOIN PRODUCTS p ON p.product_id = o.product_id;
