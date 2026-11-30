/* =============================================================================
   03_load_data.sql
   Purpose : Load the three CSVs from the internal stage into the tables.

   STEP A - put the files on the stage (pick ONE option)
   ---------------------------------------------------------------------------
   Option 1: Snowsight UI
     Data > Databases > DE_PROJECT1 > KASI_MART > Stages > KASI_MART_STAGE
     > "+ Files" > upload data/customers.csv, data/products.csv, data/orders.csv

   Option 2: SnowSQL / Snowflake CLI (run from the repo root; PUT does not
             work inside a Snowsight worksheet)
       PUT file://data/customers.csv @DE_PROJECT1.KASI_MART.KASI_MART_STAGE AUTO_COMPRESS=TRUE OVERWRITE=TRUE;
       PUT file://data/products.csv  @DE_PROJECT1.KASI_MART.KASI_MART_STAGE AUTO_COMPRESS=TRUE OVERWRITE=TRUE;
       PUT file://data/orders.csv    @DE_PROJECT1.KASI_MART.KASI_MART_STAGE AUTO_COMPRESS=TRUE OVERWRITE=TRUE;

   STEP B - run this script.
   The PATTERNs below match both "file.csv" (UI upload) and "file.csv.gz"
   (PUT with AUTO_COMPRESS). Use one upload option only - if both copies sit
   on the stage, rows load twice and the row-count check in
   04_validate_load.sql will FAIL.
   CSV column order matches table column order, so no column mapping is
   needed.
   ========================================================================== */

USE WAREHOUSE COMPUTE_WH;
USE SCHEMA DE_PROJECT1.KASI_MART;

-- Confirm the three files are on the stage before loading.
LIST @KASI_MART_STAGE;

-- Start from empty tables so a re-run never double-loads.
-- (FORCE = TRUE below lets COPY reload files it has already loaded.)
TRUNCATE TABLE IF EXISTS ORDERS;
TRUNCATE TABLE IF EXISTS CUSTOMERS;
TRUNCATE TABLE IF EXISTS PRODUCTS;

-- Dimensions first, then the fact table. ------------------------------------
COPY INTO CUSTOMERS
    FROM @KASI_MART_STAGE
    PATTERN     = '.*customers[.]csv([.]gz)?'
    FILE_FORMAT = (FORMAT_NAME = 'CSV_WITH_HEADER')
    ON_ERROR    = 'ABORT_STATEMENT'
    FORCE       = TRUE;

COPY INTO PRODUCTS
    FROM @KASI_MART_STAGE
    PATTERN     = '.*products[.]csv([.]gz)?'
    FILE_FORMAT = (FORMAT_NAME = 'CSV_WITH_HEADER')
    ON_ERROR    = 'ABORT_STATEMENT'
    FORCE       = TRUE;

COPY INTO ORDERS
    FROM @KASI_MART_STAGE
    PATTERN     = '.*orders[.]csv([.]gz)?'
    FILE_FORMAT = (FORMAT_NAME = 'CSV_WITH_HEADER')
    ON_ERROR    = 'ABORT_STATEMENT'
    FORCE       = TRUE;

-- Each COPY returns rows_parsed / rows_loaded per file.
-- Expected: customers 50, products 20, orders 150, errors_seen 0.
-- Screenshot these results for the submission.
