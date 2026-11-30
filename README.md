# Kasi Mart — Data Engineering Project 1 (Snowflake)

Load Kasi Mart's customers, products and orders CSVs into Snowflake with typed tables, validate the load, and answer four revenue questions in SQL.

| | |
|---|---|
| **Platform** | Snowflake (only platform accepted for marking) |
| **Database / schema** | `DE_PROJECT1.KASI_MART` |
| **Deadline** | 14 September 2026 |
| **Brief** | [docs/ASSIGNMENT.md](docs/ASSIGNMENT.md) |

---

## Repository layout

```
.
├── README.md                    You are here
├── data/                        Source CSVs. Do not edit them.
│   ├── customers.csv            50 rows  · dimension
│   ├── products.csv             20 rows  · dimension
│   └── orders.csv              150 rows  · fact
├── sql/                         Run in numeric order
│   ├── 01_setup.sql             Database, schema, file format, stage
│   ├── 02_create_tables.sql     Typed tables + PK/FK constraints
│   ├── 03_load_data.sql         Upload instructions + COPY INTO
│   ├── 04_validate_load.sql     Row counts + data-quality checks
│   └── 05_analysis_queries.sql  The four required queries
├── docs/
│   ├── ASSIGNMENT.md            Original project brief and marking rubric
│   ├── WRITEUP.md               One paragraph per query (submission write-up)
│   └── DATA_QUALITY.md          Profiling results and known data quirks
└── results/                     Screenshots and query exports for submission
    └── README.md                What to save here, and the file names to use
```

---

## How to run

**Prerequisites:** a Snowflake account (a trial account works), a role that can create databases (`SYSADMIN` or `ACCOUNTADMIN`), and a warehouse. The scripts use `COMPUTE_WH`. If your warehouse has a different name, change the `USE WAREHOUSE` lines.

| Step | Script | What it does | Check |
|---|---|---|---|
| 1 | `sql/01_setup.sql` | Creates `DE_PROJECT1`, `KASI_MART`, the `CSV_WITH_HEADER` file format and the `KASI_MART_STAGE` stage | Objects show under **Data › Databases** |
| 2 | `sql/02_create_tables.sql` | Creates `CUSTOMERS`, `PRODUCTS` and `ORDERS` | 3 empty tables |
| 3 | Upload the CSVs | Upload with Snowsight (**Stage › + Files**) or with `PUT` (see the header of `03_load_data.sql`). Use one method only. | `LIST @KASI_MART_STAGE` shows 3 files |
| 4 | `sql/03_load_data.sql` | Runs `TRUNCATE` and then `COPY INTO` for each table | `rows_loaded`: 50 / 20 / 150, `errors_seen` = 0 |
| 5 | `sql/04_validate_load.sql` | Checks row counts, duplicate keys, orphan foreign keys and value ranges | Every check is `PASS` or `INFO` |
| 6 | `sql/05_analysis_queries.sql` | Runs the four analysis queries | 150 / 50 / 4 / 5 rows |

You can re-run any step. Re-running step 2 empties the tables, so run steps 4–6 again afterwards.

---

## Data model

Star schema: one fact table (`ORDERS`) and two dimension tables. Each order contains exactly one product, so the grain is **one row per order**.

```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : places
    PRODUCTS  ||--o{ ORDERS : "appears in"

    CUSTOMERS {
        VARCHAR_10  customer_id PK
        VARCHAR_100 customer_name
        VARCHAR_255 email
        VARCHAR_50  province
        DATE        signup_date
    }
    PRODUCTS {
        VARCHAR_10   product_id PK
        VARCHAR_100  product_name
        VARCHAR_50   category
        NUMBER_10_2  unit_price
    }
    ORDERS {
        VARCHAR_10  order_id PK
        VARCHAR_10  customer_id FK
        VARCHAR_10  product_id FK
        DATE        order_date
        NUMBER_5_0  quantity
    }
```

### Data dictionary

| Table | Column | Type | Notes |
|---|---|---|---|
| CUSTOMERS | `customer_id` | VARCHAR(10) | PK, e.g. `C001` |
| | `customer_name` | VARCHAR(100) | **Not unique.** 4 names appear twice, so always group by `customer_id` |
| | `email` | VARCHAR(255) | |
| | `province` | VARCHAR(50) | One of the 9 South African provinces |
| | `signup_date` | DATE | 2025-01-07 → 2026-08-21 |
| PRODUCTS | `product_id` | VARCHAR(10) | PK, e.g. `P001` |
| | `product_name` | VARCHAR(100) | |
| | `category` | VARCHAR(50) | Electronics, Home, Fashion, Beauty (5 products each) |
| | `unit_price` | NUMBER(10,2) | ZAR. Exact decimal, so revenue sums do not pick up float rounding errors |
| ORDERS | `order_id` | VARCHAR(10) | PK, e.g. `O0001` |
| | `customer_id` | VARCHAR(10) | FK → CUSTOMERS |
| | `product_id` | VARCHAR(10) | FK → PRODUCTS |
| | `order_date` | DATE | 2026-01-01 → 2026-09-03 |
| | `quantity` | NUMBER(5,0) | Whole units, 1–5 |

**Derived measure:** `line_revenue = quantity × unit_price`

---

## Design decisions

| Decision | Why |
|---|---|
| `NUMBER(10,2)` for price, `DATE` for dates, not `VARCHAR` | The brief requires correct types. Exact decimals keep revenue totals accurate, and DATE columns allow date filtering and date arithmetic. |
| PK/FK constraints declared **and** checked in `04_validate_load.sql` | Snowflake stores PK/FK constraints but does not enforce them; it only enforces `NOT NULL`. The constraints document the model, and the validation script confirms the keys actually hold. |
| Named file format and internal stage | Load settings are defined once and reused, so the load can be repeated the same way. |
| `TRUNCATE` + `COPY … FORCE = TRUE` | Re-running the load never duplicates rows. |
| `ON_ERROR = 'ABORT_STATEMENT'` | A bad row stops the load instead of being skipped silently. |
| Query 2 starts from `CUSTOMERS` with `LEFT JOIN` | Customer C034 has no orders. An inner join would leave them out; the left join keeps them with R0.00. |
| Query 4 uses `RANK()` + `QUALIFY` instead of `LIMIT 5` | If two customers tie for 5th place, both are kept instead of one being dropped at random. |

---

## Results at a glance

Total revenue is **R257,334.86** across 150 orders (466 units).

| Query | Rows | Headline |
|---|---|---|
| 1. Order detail | 150 | Line revenue ranges from R88.05 to R5,341.35, with an average of R1,715.57 |
| 2. Revenue per customer | 50 | 49 of 50 customers ordered. Top spender: Nomvula Coetzee (C011), R11,721.14 |
| 3. Revenue per category | 4 | Beauty leads with 33.8% of revenue despite having the fewest orders |
| 4. Top 5 customers | 5 | The top 5 (10% of customers) account for 20.0% of revenue |

The full interpretation is in **[docs/WRITEUP.md](docs/WRITEUP.md)**.

> These figures come from running the SQL in this repo locally against `data/*.csv` (DuckDB). Confirm them against your Snowflake output before you submit, and submit the Snowflake results.

---

## Data quality summary

The checks in `sql/04_validate_load.sql` found:

- ✅ No duplicate keys, no orphan foreign keys, no blank values, and every date parses
- ℹ️ 34 orders (22.7%) are dated **before** the customer's `signup_date`. This is a source-data issue: it is flagged but not fixed, because the brief says not to edit the CSVs
- ℹ️ 1 customer (C034) has no orders
- ℹ️ 4 customer names are shared by two different IDs each
- ℹ️ Unit prices look synthetic. For example, Lip Balm costs R1,068.27 while a Smart Watch costs R103.56

Details are in **[docs/DATA_QUALITY.md](docs/DATA_QUALITY.md)**.

---

## Submission checklist

Mapped to the marking rubric in [docs/ASSIGNMENT.md](docs/ASSIGNMENT.md).

| ✔ | Deliverable | Source | Points |
|---|---|---|---|
| ☐ | Screenshot of the database, schema and tables | `results/01_database_tables.png` | 20 |
| ☐ | Load statements (COPY INTO) and row-count confirmation | `sql/03_load_data.sql` + `results/02_row_counts.png` | 15 |
| ☐ | Query 1 SQL and results | `sql/05_analysis_queries.sql` + `results/q1_order_detail.csv` | 15 |
| ☐ | Query 2 SQL and results | `sql/05_analysis_queries.sql` + `results/q2_revenue_per_customer.csv` | 15 |
| ☐ | Query 3 SQL and results | `sql/05_analysis_queries.sql` + `results/q3_revenue_per_category.csv` | 15 |
| ☐ | Query 4 SQL and results | `sql/05_analysis_queries.sql` + `results/q4_top5_customers.csv` | 10 |
| ☐ | Write-up paragraphs | `docs/WRITEUP.md` | 10 |

This project feeds into the capstone (`BrightLearn_Snowflake_Capstone.md`, which is not in this repo).
