-- 02 LOAD: copy the uploaded file into a raw table.
-- First upload motor_portfolio.csv.gz to the stage CLAIM_RISK.RAW.MOTOR_STAGE.

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE CLAIMS_WH;
USE SCHEMA CLAIM_RISK.RAW;

-- You should see motor_portfolio.csv.gz here. If not, the upload didn't land.
LIST @MOTOR_STAGE;

CREATE OR REPLACE TABLE MOTOR_PORTFOLIO (
    insured_id                  INTEGER,
    year                        INTEGER,
    policy_type                 VARCHAR,
    policy_status               VARCHAR,
    business_type               VARCHAR,
    payment_frequency           VARCHAR,
    bonus_score                 VARCHAR,
    driver_age                  INTEGER,
    vehicle_age                 INTEGER,
    age_driving_licence         INTEGER,
    fuel_type                   VARCHAR,
    vehicle_value               FLOAT,
    seats                       INTEGER,
    power_to_weight_ratio       FLOAT,
    vehicle_brand               VARCHAR,
    municipality_type           VARCHAR,
    circulation_area            VARCHAR,
    total_premium               FLOAT,
    liability_premium           FLOAT,
    property_damage_premium     FLOAT,
    theft_premium               FLOAT,
    fire_premium                FLOAT,
    glass_premium               FLOAT,
    legal_protection_premium    FLOAT,
    occupants_premium           FLOAT,
    total_claims                INTEGER,
    liability_claims            INTEGER,
    liability_property_claims   INTEGER,
    liability_injury_claims     INTEGER,
    property_claims             INTEGER,
    theft_claims                INTEGER,
    fire_claims                 INTEGER,
    glass_claims                INTEGER,
    legal_protection_claims     INTEGER,
    occupants_claims            INTEGER,
    total_incurred              FLOAT,
    liability_incurred          FLOAT,
    liability_property_incurred FLOAT,
    liability_injury_incurred   FLOAT,
    property_incurred           FLOAT,
    theft_incurred              FLOAT,
    fire_incurred               FLOAT,
    glass_incurred              FLOAT,
    legal_protection_incurred   FLOAT,
    occupants_incurred          FLOAT,
    total_exposure              FLOAT,
    liability_exposure          FLOAT
);

-- ABORT_STATEMENT means one bad row stops the load instead of being skipped quietly.
COPY INTO MOTOR_PORTFOLIO
FROM @MOTOR_STAGE
PATTERN = '.*motor_portfolio.*'
FILE_FORMAT = (FORMAT_NAME = 'MOTOR_CSV')
ON_ERROR = ABORT_STATEMENT;

-- Expect 354140
SELECT COUNT(*) AS rows_loaded FROM MOTOR_PORTFOLIO;
