-- 07 RISK AND PRICING: three questions for a retention, risk or pricing team.
-- Run one query at a time.

USE WAREHOUSE CLAIMS_WH;
USE SCHEMA CLAIM_RISK.MART;

-- Query 1: Which existing or new customers leave most, and did they have a claim that year?
SELECT
    p.business_type_label,
    CASE WHEN f.has_claim = 1 THEN 'Had a claim' ELSE 'No claim' END AS claim_this_year,
    COUNT(f.left_next_year)                                          AS customers,
    ROUND(AVG(f.left_next_year) * 100, 1)                            AS leave_rate_pct
FROM FCT_POLICY_YEAR AS f
JOIN DIM_POLICY AS p ON p.policy_key = f.policy_key
WHERE f.year < 2024
GROUP BY p.business_type_label, claim_this_year
ORDER BY leave_rate_pct DESC;

-- Query 2: Do customers with past claims claim again?
-- Looks at customers insured in all three years and counts their claim years in 2022 and 2023.
WITH history AS (
    SELECT
        driver_key,
        MAX(CASE WHEN year = 2022 THEN has_claim END) AS claim_2022,
        MAX(CASE WHEN year = 2023 THEN has_claim END) AS claim_2023,
        MAX(CASE WHEN year = 2024 THEN has_claim END) AS claim_2024
    FROM FCT_POLICY_YEAR
    GROUP BY driver_key
)
SELECT
    claim_2022 + claim_2023            AS earlier_claim_years,
    COUNT(*)                           AS customers,
    ROUND(AVG(claim_2024) * 100, 1)    AS claim_rate_2024_pct
FROM history
WHERE claim_2022 IS NOT NULL
  AND claim_2023 IS NOT NULL
  AND claim_2024 IS NOT NULL
GROUP BY earlier_claim_years
ORDER BY earlier_claim_years;

-- Query 3: Does each policy type bring in enough premium to cover its claims?
-- Loss ratio = claim cost / premium. Near 100% means almost all the premium went to claims.
SELECT
    p.policy_type_label,
    COUNT(*)                                                    AS policies,
    ROUND(SUM(f.total_premium) / SUM(f.total_exposure), 0)      AS premium_per_year,
    ROUND(SUM(f.total_claims) / SUM(f.total_exposure), 2)       AS claims_per_year,
    ROUND(SUM(f.total_incurred) / SUM(f.total_premium) * 100, 1) AS loss_ratio_pct
FROM FCT_POLICY_YEAR AS f
JOIN DIM_POLICY AS p ON p.policy_key = f.policy_key
GROUP BY p.policy_type_label
ORDER BY loss_ratio_pct DESC;
