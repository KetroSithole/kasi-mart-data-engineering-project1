# Results

Save your Snowflake evidence here for submission. Use the file names below so they match the checklist in the main [README](../README.md#submission-checklist).

| File | What it shows | How to get it |
|---|---|---|
| `01_database_tables.png` | `DE_PROJECT1` › `KASI_MART` › the 3 tables | Screenshot of the Snowsight **Data › Databases** tree |
| `02_row_counts.png` | Row-count check: 50 / 20 / 150, all `PASS` | Run section 1 of `sql/04_validate_load.sql` and screenshot the result |
| `03_dq_checks.png` | Data-quality checks | Run section 2 of `sql/04_validate_load.sql` and screenshot the result |
| `q1_order_detail.csv` | Query 1: 150 rows | Run the query, then **Download results › CSV** |
| `q2_revenue_per_customer.csv` | Query 2: 50 rows | Same as above |
| `q3_revenue_per_category.csv` | Query 3: 4 rows | Same as above |
| `q4_top5_customers.csv` | Query 4: 5 rows | Same as above |

Expected values for checking your results are in [docs/WRITEUP.md](../docs/WRITEUP.md).
