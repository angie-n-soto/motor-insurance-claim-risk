-- 05 POWER BI ACCESS: a read-only role, plus a short-lived token to sign in with.
-- Power BI can't answer Snowflake's MFA prompt, so it signs in with a token instead.

-- NOTE: ACCOUNTADMIN is used here only because this is a solo trial account
-- where it's the one role that exists. In a team/production setup, run the
-- grants from a dedicated admin role (e.g. SECURITYADMIN), not day-to-day
-- ACCOUNTADMIN.
USE ROLE ACCOUNTADMIN;

-- This role can read the finished tables and nothing else.
CREATE ROLE IF NOT EXISTS POWERBI_READER;
GRANT USAGE ON WAREHOUSE CLAIMS_WH            TO ROLE POWERBI_READER;
GRANT USAGE ON DATABASE CLAIM_RISK            TO ROLE POWERBI_READER;
GRANT USAGE ON SCHEMA CLAIM_RISK.MART         TO ROLE POWERBI_READER;
GRANT SELECT ON ALL TABLES    IN SCHEMA CLAIM_RISK.MART TO ROLE POWERBI_READER;
-- FUTURE TABLES so a mart table created later is readable too; without this,
-- adding a table silently breaks the Power BI refresh (no SELECT on it).
GRANT SELECT ON FUTURE TABLES IN SCHEMA CLAIM_RISK.MART TO ROLE POWERBI_READER;

-- NOTE: in production, create a dedicated service user for Power BI and attach
-- the token to it, so the BI connection isn't tied to a person's account.
-- Kept as CURRENT_USER() here because this is a single-user trial.
SET my_user = CURRENT_USER();
GRANT ROLE POWERBI_READER TO USER IDENTIFIER($my_user);  -- if this fails: TO USER "your_username"

-- The two things to type into Power BI. Copy both.
SELECT
    LOWER(REPLACE(CURRENT_ORGANIZATION_NAME() || '-' || CURRENT_ACCOUNT_NAME(), '_', '-'))
        || '.snowflakecomputing.com'          AS server,
    CURRENT_USER()                            AS username;

-- Sign in to Power BI with the LOGIN_NAME shown here (it can be your email).
-- DESC USER "your_username";

-- Run this LAST and on its own. Copy token_secret right away: it is shown only once.
-- Treat it like a password. Never commit it, screenshot it or paste it in a chat.
-- It works for Power BI for 24 hours. If you need to refresh later, run it again
-- with a new name (POWERBI_TOKEN_2).
ALTER USER ADD PROGRAMMATIC ACCESS TOKEN POWERBI_TOKEN
    ROLE_RESTRICTION = 'POWERBI_READER'
    DAYS_TO_EXPIRY = 1
    MINS_TO_BYPASS_NETWORK_POLICY_REQUIREMENT = 1440;
