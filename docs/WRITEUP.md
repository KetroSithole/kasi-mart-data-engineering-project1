# Write-up: Kasi Mart Revenue Analysis

One paragraph per query, as the brief requires. The SQL for all four queries is in [`sql/05_analysis_queries.sql`](../sql/05_analysis_queries.sql).

**Revenue definition:** `line_revenue = quantity × unit_price` (ZAR). The data has no price history, so every order is valued at the current price in `PRODUCTS`.

> **Source of figures:** the numbers below come from running this repo's SQL locally against `data/*.csv`. Check them against your Snowflake results before you submit.

---

## Query 1: Order detail with line revenue

This query joins all 150 orders to their customer and product and calculates `line_revenue` for each one, which turns three separate tables into one readable sales ledger. For example, order O0001 is Naledi Ndlovu buying 4 × Shampoo (Beauty) at R623.66, giving R2,494.64. Line revenue ranges from R88.05 (one Desk Lamp) to R5,341.35, with an average of R1,715.57 per order, and the 150 lines add up to R257,334.86. The result has exactly 150 rows, the same as the `ORDERS` table, which confirms that no order failed to match a customer or product. Every later analysis builds on this table, so it has to be complete and correct first.

| order_id | order_date | customer_name | product_name | category | quantity | unit_price | line_revenue |
|---|---|---|---|---|---|---|---|
| O0001 | 2026-07-26 | Naledi Ndlovu | Shampoo | Beauty | 4 | 623.66 | 2,494.64 |
| O0002 | 2026-01-25 | Zanele Mbeki | USB-C Cable | Electronics | 4 | 151.71 | 606.84 |
| O0003 | 2026-04-16 | Pieter Coetzee | Sunglasses | Fashion | 4 | 655.85 | 2,623.40 |
| … | | | | | | | *150 rows* |

---

## Query 2: Total revenue per customer

This query totals revenue for each of the 50 customers. It starts from `CUSTOMERS` and uses `LEFT JOIN`s, so a customer with no orders still appears with R0.00 instead of being left out. Spend varies widely: Nomvula Coetzee (C011) spent R11,721.14, while the lowest-spending customer who did order, Sam Van der Merwe (C033), spent R583.76, about 20× less. The typical (median) customer spent about R5,286. One customer, Sam Naidoo (C034, Northern Cape), signed up but never ordered, which makes them an obvious target for a re-engagement campaign. The query groups by `customer_id` rather than name because four names belong to two different customers each (for example, there are two customers called Naledi Dlamini). Grouping by name would wrongly merge their spend.

| customer_id | customer_name | province | order_count | total_revenue |
|---|---|---|---|---|
| C011 | Nomvula Coetzee | Limpopo | 5 | 11,721.14 |
| C043 | Karabo Nkosi | Western Cape | 6 | 11,004.24 |
| C016 | Naledi Ndlovu | Free State | 8 | 10,686.07 |
| … | | | | *50 rows* |
| C033 | Sam Van der Merwe | Mpumalanga | 1 | 583.76 |
| C034 | Sam Naidoo | Northern Cape | 0 | 0.00 |

---

## Query 3: Total revenue per product category

This query shows which categories bring in the most revenue and each category's share of the total. **Beauty leads with R87,091.16 (33.8%)**, even though it has the fewest orders (33). Fashion and Electronics have the most orders (40 each) but bring in the least revenue (19.4% and 18.5%). Price, not order volume, explains the difference: Lip Balm costs R1,068.27, and that one product earned R35,252.91, or 13.7% of all revenue. This matters for decisions about stock and marketing spend: comparing categories by order count alone would give the wrong ranking. One caveat: the prices look synthetic (Lip Balm costs more than ten times as much as a Smart Watch at R103.56), so check the price list before acting on this ranking.

| category | order_count | units_sold | total_revenue | pct_of_total_revenue |
|---|---|---|---|---|
| Beauty | 33 | 102 | 87,091.16 | 33.8 |
| Home | 37 | 123 | 72,908.94 | 28.3 |
| Fashion | 40 | 136 | 49,810.15 | 19.4 |
| Electronics | 40 | 105 | 47,524.61 | 18.5 |
| **Total** | **150** | **466** | **257,334.86** | **100.0** |

---

## Query 4: Top 5 customers by total spend

This query ranks customers by spend and keeps the top five. It uses `RANK()` with `QUALIFY`, so a tie for fifth place would keep both customers (the current data has no tie). Together the top five spent **R51,492.62, which is 20.0% of all revenue from 10% of the customer base**. This is real concentration, but not a dangerous level of it. Two of the five live in Limpopo. Naledi Ndlovu placed the most orders of anyone (8), while Nomvula Coetzee reached first place with fewer, higher-value orders. These customers are the first ones to look after with loyalty rewards or early access to new products: losing any one of them would cost more revenue than losing several of the lowest spenders.

| spend_rank | customer_id | customer_name | province | order_count | total_spend |
|---|---|---|---|---|---|
| 1 | C011 | Nomvula Coetzee | Limpopo | 5 | 11,721.14 |
| 2 | C043 | Karabo Nkosi | Western Cape | 6 | 11,004.24 |
| 3 | C016 | Naledi Ndlovu | Free State | 8 | 10,686.07 |
| 4 | C050 | Fatima Sithole | Limpopo | 5 | 9,113.00 |
| 5 | C040 | Michael Els | Eastern Cape | 4 | 8,968.17 |
