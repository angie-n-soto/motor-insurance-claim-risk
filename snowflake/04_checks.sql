-- 04 CHECKS: prove the tables are right before anyone sees a chart.

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE CLAIMS_WH;
USE SCHEMA CLAIM_RISK.MART;

-- A. Every row should say PASS.
SELECT 'raw row count is 354,140' AS check_name,
       CASE WHEN COUNT(*) = 354140 THEN 'PASS' ELSE 'FAIL' END AS result
FROM CLAIM_RISK.RAW.MOTOR_PORTFOLIO
UNION ALL
SELECT 'fact row count is 354,091',
       CASE WHEN COUNT(*) = 354091 THEN 'PASS' ELSE 'FAIL' END
FROM FCT_POLICY_YEAR
UNION ALL
SELECT 'no duplicate customer-years',
       CASE WHEN COUNT(*) = COUNT(DISTINCT policy_year_id) THEN 'PASS' ELSE 'FAIL' END
FROM FCT_POLICY_YEAR
UNION ALL
SELECT 'dim_policy keys are unique',
       CASE WHEN COUNT(*) = COUNT(DISTINCT policy_key) THEN 'PASS' ELSE 'FAIL' END
FROM DIM_POLICY
UNION ALL
SELECT 'dim_vehicle keys are unique',
       CASE WHEN COUNT(*) = COUNT(DISTINCT vehicle_key) THEN 'PASS' ELSE 'FAIL' END
FROM DIM_VEHICLE
UNION ALL
SELECT 'every fact row matches all four dimensions',
       CASE WHEN COUNT(*) = 354091 THEN 'PASS' ELSE 'FAIL' END
FROM FCT_POLICY_YEAR AS f
JOIN DIM_POLICY  AS p ON p.policy_key  = f.policy_key
JOIN DIM_VEHICLE AS v ON v.vehicle_key = f.vehicle_key
JOIN DIM_DRIVER  AS d ON d.driver_key  = f.driver_key
JOIN DIM_YEAR    AS y ON y.year        = f.year;

-- B. The headline finding: who leaves?
SELECT
    p.payment_frequency_label,
    COUNT(f.left_next_year)                 AS customers,
    ROUND(AVG(f.left_next_year) * 100, 1)   AS leave_rate_pct
FROM FCT_POLICY_YEAR AS f
JOIN DIM_POLICY AS p ON p.policy_key = f.policy_key
WHERE f.year < 2024
GROUP BY p.payment_frequency_label
ORDER BY leave_rate_pct DESC;
