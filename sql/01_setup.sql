/* =============================================================================
   01_setup.sql
   Kasi Mart - Data Engineering Project 1
   Purpose : Create the database, schema, CSV file format and internal stage.
   Run as  : A role that can create databases (e.g. SYSADMIN or ACCOUNTADMIN
             on a trial account).
   Re-run  : Safe. Uses IF NOT EXISTS / OR REPLACE.
   ========================================================================== */

-- Compute: change COMPUTE_WH if your account uses a different warehouse name.
USE WAREHOUSE COMPUTE_WH;

-- Database + schema -----------------------------------------------------------
CREATE DATABASE IF NOT EXISTS DE_PROJECT1
    COMMENT = 'Data Engineering Project 1 - Kasi Mart sales data';

CREATE SCHEMA IF NOT EXISTS DE_PROJECT1.KASI_MART
    COMMENT = 'Customers, products and orders loaded from the project CSVs';

USE SCHEMA DE_PROJECT1.KASI_MART;

-- File format -----------------------------------------------------------------
-- Matches the source files: comma-delimited, one header row, ISO dates,
-- no quoted fields today (but tolerated if they appear).
CREATE OR REPLACE FILE FORMAT CSV_WITH_HEADER
    TYPE                           = CSV
    FIELD_DELIMITER                = ','
    SKIP_HEADER                    = 1
    FIELD_OPTIONALLY_ENCLOSED_BY   = '"'
    TRIM_SPACE                     = TRUE
    EMPTY_FIELD_AS_NULL            = TRUE
    DATE_FORMAT                    = 'YYYY-MM-DD'
    ERROR_ON_COLUMN_COUNT_MISMATCH = TRUE
    COMMENT = 'Header-row CSV with ISO-8601 dates';

-- Internal stage ----------------------------------------------------------------
-- The three CSVs are uploaded here before COPY INTO (see 03_load_data.sql).
CREATE STAGE IF NOT EXISTS KASI_MART_STAGE
    FILE_FORMAT = (FORMAT_NAME = 'CSV_WITH_HEADER')
    COMMENT     = 'Landing area for the project CSV files';
