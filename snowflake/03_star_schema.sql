-- 03 STAR SCHEMA: one fact table and four dimensions.
-- Same rules as the dbt models in dbt/models, written for Snowflake.

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE CLAIMS_WH;
USE SCHEMA CLAIM_RISK.MART;

-- Cleaned rows. Keys are hashes of the columns that define each dimension.
CREATE OR REPLACE VIEW STG_POLICIES AS
SELECT
    p.*,
    MD5(COALESCE(vehicle_brand, '~') || '|' || COALESCE(fuel_type, 'missing') || '|' ||
        COALESCE(CAST(seats AS VARCHAR), '~') || '|' ||
        COALESCE(CAST(vehicle_value AS VARCHAR), '~') || '|' ||
        COALESCE(CAST(power_to_weight_ratio AS VARCHAR), '~'))       AS vehicle_key,
    MD5(policy_type || '|' || business_type || '|' || payment_frequency || '|' ||
        bonus_score || '|' || municipality_type || '|' || circulation_area) AS policy_key,
    -- next year this customer appears in the file (NULL = never again)
    LEAD(year) OVER (PARTITION BY insured_id ORDER BY year)          AS next_year
FROM CLAIM_RISK.RAW.MOTOR_PORTFOLIO AS p;

-- FACT: one row per customer per year, only policies that were active (exposure > 0).
CREATE OR REPLACE TABLE FCT_POLICY_YEAR AS
SELECT
    CAST(insured_id AS VARCHAR) || '-' || CAST(year AS VARCHAR)      AS policy_year_id,
    CAST(insured_id AS VARCHAR)                                      AS driver_key,
    policy_key,
    vehicle_key,
    year,
    CASE
        WHEN driver_age < 25 THEN '18-24'
        WHEN driver_age < 35 THEN '25-34'
        WHEN driver_age < 45 THEN '35-44'
        WHEN driver_age < 55 THEN '45-54'
        WHEN driver_age < 65 THEN '55-64'
        ELSE '65+'
    END                                                              AS driver_age_band,
    total_exposure,
    total_premium,
    total_claims,
    total_incurred,
    CASE WHEN total_claims > 0 THEN 1 ELSE 0 END                     AS has_claim,
    -- 1 = did not come back the next year. 2024 is NULL: there is no 2025 data to check.
    CASE
        WHEN year = 2024 THEN NULL
        WHEN next_year = year + 1 THEN 0
        ELSE 1
    END                                                              AS left_next_year
FROM STG_POLICIES
WHERE total_exposure > 0;

-- DIMENSION: policy terms
CREATE OR REPLACE TABLE DIM_POLICY AS
SELECT DISTINCT
    policy_key,
    policy_type,
    CASE policy_type
        WHEN 'TP'     THEN 'Third-party only'
        WHEN 'TPG'    THEN 'Third-party + glass'
        WHEN 'CC'     THEN 'Third-party + extras'
        WHEN 'COMP_E' THEN 'Comprehensive, with excess'
        WHEN 'COMP_N' THEN 'Comprehensive, no excess'
    END                                                              AS policy_type_label,
    CASE payment_frequency
        WHEN 'A' THEN 'Annual' WHEN 'S' THEN 'Semiannual' WHEN 'Q' THEN 'Quarterly'
    END                                                              AS payment_frequency_label,
    CASE business_type
        WHEN 'NB' THEN 'New business' WHEN 'P' THEN 'Existing portfolio'
    END                                                              AS business_type_label,
    bonus_score,
    CASE municipality_type
        WHEN 'I' THEN 'Inland' WHEN 'C' THEN 'Coastal' WHEN 'IS' THEN 'Islands'
    END                                                              AS municipality_type_label,
    CASE circulation_area WHEN 'U' THEN 'Urban' WHEN 'R' THEN 'Rural' END AS circulation_area_label
FROM STG_POLICIES;

-- DIMENSION: vehicles
CREATE OR REPLACE TABLE DIM_VEHICLE AS
SELECT DISTINCT
    vehicle_key,
    vehicle_brand,
    CASE fuel_type WHEN 'D' THEN 'Diesel' WHEN 'G' THEN 'Gasoline' ELSE 'Not recorded' END AS fuel_type_label,
    vehicle_value
FROM STG_POLICIES;

-- DIMENSION: customers
CREATE OR REPLACE TABLE DIM_DRIVER AS
SELECT
    CAST(insured_id AS VARCHAR)                                      AS driver_key,
    MIN(year)                                                        AS first_year,
    MAX(year)                                                        AS last_year,
    COUNT(*)                                                         AS policy_years
FROM STG_POLICIES
GROUP BY insured_id;

-- DIMENSION: years
CREATE OR REPLACE TABLE DIM_YEAR AS
SELECT DISTINCT year FROM STG_POLICIES;
