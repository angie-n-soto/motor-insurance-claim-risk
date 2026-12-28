-- 01 SETUP: a small warehouse, a database, and two schemas.
-- Run top to bottom in a Snowflake worksheet (select all, then Ctrl+Enter).

USE ROLE ACCOUNTADMIN;

-- A warehouse is the compute that runs queries. XSMALL is the cheapest size,
-- and AUTO_SUSPEND = 60 stops the meter after 60 idle seconds.
CREATE WAREHOUSE IF NOT EXISTS CLAIMS_WH
    WAREHOUSE_SIZE = 'XSMALL'
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE;

CREATE DATABASE IF NOT EXISTS CLAIM_RISK;
CREATE SCHEMA IF NOT EXISTS CLAIM_RISK.RAW;    -- the file exactly as received
CREATE SCHEMA IF NOT EXISTS CLAIM_RISK.MART;   -- the star schema for reporting

USE WAREHOUSE CLAIMS_WH;
USE SCHEMA CLAIM_RISK.RAW;

-- How to read the file: semicolons between fields, text in double quotes,
-- one header row, and blanks or NA mean "missing".
CREATE OR REPLACE FILE FORMAT MOTOR_CSV
    TYPE = CSV
    FIELD_DELIMITER = ';'
    SKIP_HEADER = 1
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    NULL_IF = ('', 'NA');

-- A stage is the landing folder for files before they are loaded.
CREATE STAGE IF NOT EXISTS MOTOR_STAGE FILE_FORMAT = MOTOR_CSV;
