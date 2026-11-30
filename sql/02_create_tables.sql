/* =============================================================================
   02_create_tables.sql
   Purpose : Create the two dimension tables and one fact table with
             column-appropriate data types.
   Re-run  : CREATE OR REPLACE drops existing data - re-run 03_load_data.sql
             afterwards.

   Note    : Snowflake records PRIMARY KEY / FOREIGN KEY constraints but does
             NOT enforce them (only NOT NULL is enforced). Key integrity is
             therefore checked explicitly in 04_validate_load.sql.
   ========================================================================== */

USE SCHEMA DE_PROJECT1.KASI_MART;

-- Drop the fact table first so the dimensions it references can be replaced.
DROP TABLE IF EXISTS ORDERS;

-- Dimension: customers (50 rows expected) ------------------------------------
CREATE OR REPLACE TABLE CUSTOMERS (
    customer_id    VARCHAR(10)   NOT NULL,   -- e.g. C001
    customer_name  VARCHAR(100)  NOT NULL,
    email          VARCHAR(255),
    province       VARCHAR(50),               -- SA province
    signup_date    DATE,
    CONSTRAINT pk_customers PRIMARY KEY (customer_id)
)
COMMENT = 'Dimension - one row per Kasi Mart customer';

-- Dimension: products (20 rows expected) -------------------------------------
CREATE OR REPLACE TABLE PRODUCTS (
    product_id     VARCHAR(10)   NOT NULL,   -- e.g. P001
    product_name   VARCHAR(100)  NOT NULL,
    category       VARCHAR(50)   NOT NULL,   -- Electronics | Home | Fashion | Beauty
    unit_price     NUMBER(10,2)  NOT NULL,   -- ZAR, 2 decimal places
    CONSTRAINT pk_products PRIMARY KEY (product_id)
)
COMMENT = 'Dimension - one row per product with its current unit price (ZAR)';

-- Fact: orders (150 rows expected) -------------------------------------------
-- Grain: one row per order line (each order holds exactly one product).
CREATE OR REPLACE TABLE ORDERS (
    order_id       VARCHAR(10)   NOT NULL,   -- e.g. O0001
    customer_id    VARCHAR(10)   NOT NULL,
    product_id     VARCHAR(10)   NOT NULL,
    order_date     DATE          NOT NULL,
    quantity       NUMBER(5,0)   NOT NULL,   -- whole units
    CONSTRAINT pk_orders           PRIMARY KEY (order_id),
    CONSTRAINT fk_orders_customer  FOREIGN KEY (customer_id) REFERENCES CUSTOMERS (customer_id),
    CONSTRAINT fk_orders_product   FOREIGN KEY (product_id)  REFERENCES PRODUCTS  (product_id)
)
COMMENT = 'Fact - one row per order; revenue = quantity * products.unit_price';
