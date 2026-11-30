# Data Quality Report

I profiled the source CSVs before loading them, and `sql/04_validate_load.sql` repeats the same checks inside Snowflake. The brief says not to edit the source CSVs, so this report records problems but does not fix them.

## Checks that passed

| Check | customers | products | orders |
|---|---|---|---|
| Row count matches brief | 50 ✅ | 20 ✅ | 150 ✅ |
| Duplicate primary keys | 0 ✅ | 0 ✅ | 0 ✅ |
| Blank / null values | 0 ✅ | 0 ✅ | 0 ✅ |
| Leading/trailing whitespace | 0 ✅ | 0 ✅ | 0 ✅ |
| Dates are valid ISO `YYYY-MM-DD` | ✅ | n/a | ✅ |
| Orphan `customer_id` in orders | | | 0 ✅ |
| Orphan `product_id` in orders | | | 0 ✅ |
| `quantity` > 0 | | | ✅ (range 1–5) |
| `unit_price` > 0 | | ✅ (R88.05–R1,087.57) | |
| Duplicate emails | 0 ✅ | | |
| File encoding / line endings | ASCII, LF | ASCII, LF | ASCII, LF |

## Known issues (flagged, not fixed)

| # | Issue | Size | Effect on the four queries | Recommendation |
|---|---|---|---|---|
| 1 | Orders dated **before** the customer's `signup_date` (e.g. O0008: ordered 2026-04-29, signed up 2026-07-04) | 34 of 150 orders (22.7%) | None: the four queries do not use signup dates | Before any tenure or cohort analysis, ask the data owner what `signup_date` means. It may be a later account-upgrade date. |
| 2 | Customer with no orders: C034 Sam Naidoo | 1 customer | Query 2 handles it with a `LEFT JOIN` (shows R0.00) | Keep `LEFT JOIN`s in customer-level reports |
| 3 | Duplicate customer names: Naledi Dlamini (C002, C021), Sipho Els (C003, C020), Michael Els (C005, C040), David Fourie (C006, C015) | 4 pairs | None if you group by `customer_id`. Grouping by name would merge two customers' spend | Always group and join on `customer_id` |
| 4 | Prices don't match the product type (Lip Balm R1,068.27 > Smart Watch R103.56; Coffee Mug R700.39) | Whole price list | Category ranking (Query 3) follows these prices | Treat the data as synthetic and confirm prices before acting on category results |
| 5 | No price history: `unit_price` is a single current value | n/a | Revenue assumes today's price applied to every order | Capture the price at the time of each order in a future version |

## Profile

| Measure | Value |
|---|---|
| Order date range | 2026-01-01 → 2026-09-03 |
| Signup date range | 2025-01-07 → 2026-08-21 |
| Orders / units | 150 / 466 |
| Quantity distribution | 1: 27 · 2: 26 · 3: 29 · 4: 40 · 5: 28 |
| Customers by province | W Cape 7 · Mpumalanga 7 · N Cape 7 · Free State 6 · E Cape 6 · Gauteng 5 · Limpopo 5 · North West 4 · KZN 3 |
| Products per category | 5 each (Electronics, Home, Fashion, Beauty) |
| Products never ordered | 0 |
