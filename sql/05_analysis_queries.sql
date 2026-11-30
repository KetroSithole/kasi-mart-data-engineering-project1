/* =============================================================================
   05_analysis_queries.sql
   Purpose : The four required analysis queries.
   Revenue : line_revenue = orders.quantity * products.unit_price (ZAR).
             Prices come from the PRODUCTS table; there is no price-at-order
             history, so revenue assumes today's price applied to every order.
   ========================================================================== */

USE WAREHOUSE COMPUTE_WH;
USE SCHEMA DE_PROJECT1.KASI_MART;


/* -----------------------------------------------------------------------------
   Query 1 - Order detail
   Every order with customer name, product name, category and line_revenue.
   Expected: 150 rows (inner joins are safe - 04_validate_load.sql shows no
   orphan keys).
----------------------------------------------------------------------------- */
SELECT
    o.order_id,
    o.order_date,
    c.customer_id,
    c.customer_name,
    p.product_id,
    p.product_name,
    p.category,
    o.quantity,
    p.unit_price,
    o.quantity * p.unit_price            AS line_revenue
FROM ORDERS    o
JOIN CUSTOMERS c ON c.customer_id = o.customer_id
JOIN PRODUCTS  p ON p.product_id  = o.product_id
ORDER BY o.order_id;


/* -----------------------------------------------------------------------------
   Query 2 - Total revenue per customer
   Starts from CUSTOMERS with LEFT JOINs so customers with no orders still
   appear with 0 revenue. Grouped by customer_id, not name - several
   customers share a name (e.g. two "Naledi Dlamini").
   Expected: 50 rows.
----------------------------------------------------------------------------- */
SELECT
    c.customer_id,
    c.customer_name,
    c.province,
    COUNT(o.order_id)                              AS order_count,
    COALESCE(SUM(o.quantity), 0)                   AS units_purchased,
    COALESCE(SUM(o.quantity * p.unit_price), 0)    AS total_revenue
FROM CUSTOMERS     c
LEFT JOIN ORDERS   o ON o.customer_id = c.customer_id
LEFT JOIN PRODUCTS p ON p.product_id  = o.product_id
GROUP BY c.customer_id, c.customer_name, c.province
ORDER BY total_revenue DESC, c.customer_id;


/* -----------------------------------------------------------------------------
   Query 3 - Total revenue per product category
   Includes each category's share of total revenue.
   Expected: 4 rows.
----------------------------------------------------------------------------- */
SELECT
    p.category,
    COUNT(o.order_id)                                         AS order_count,
    SUM(o.quantity)                                           AS units_sold,
    SUM(o.quantity * p.unit_price)                            AS total_revenue,
    ROUND(100 * SUM(o.quantity * p.unit_price)
              / SUM(SUM(o.quantity * p.unit_price)) OVER (), 1) AS pct_of_total_revenue
FROM ORDERS   o
JOIN PRODUCTS p ON p.product_id = o.product_id
GROUP BY p.category
ORDER BY total_revenue DESC;


/* -----------------------------------------------------------------------------
   Query 4 - Top 5 customers by total spend
   RANK() + QUALIFY keeps ties at 5th place rather than cutting one off
   arbitrarily (as LIMIT 5 would).
   Expected: 5 rows (no ties in the current data).
----------------------------------------------------------------------------- */
SELECT
    RANK() OVER (ORDER BY SUM(o.quantity * p.unit_price) DESC) AS spend_rank,
    c.customer_id,
    c.customer_name,
    c.province,
    COUNT(o.order_id)                                          AS order_count,
    SUM(o.quantity * p.unit_price)                             AS total_spend
FROM ORDERS    o
JOIN CUSTOMERS c ON c.customer_id = o.customer_id
JOIN PRODUCTS  p ON p.product_id  = o.product_id
GROUP BY c.customer_id, c.customer_name, c.province
QUALIFY spend_rank <= 5
ORDER BY spend_rank;
