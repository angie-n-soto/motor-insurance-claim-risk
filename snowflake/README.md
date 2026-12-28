# Snowflake star schema and Power BI scorecard

The claim-risk data loaded into Snowflake, modeled as a star schema in SQL, and shown in a one-page Power BI scorecard.

![Scorecard](../dashboards/screenshots/retention_scorecard.png)

| Script | What it does |
|---|---|
| `01_setup.sql` | Warehouse (XSMALL, suspends after 60 seconds), database, schemas, file format, stage |
| `02_load.sql` | `COPY INTO` a raw table from the stage: 354,140 rows |
| `03_star_schema.sql` | `FCT_POLICY_YEAR` plus policy, vehicle, driver and year dimensions |
| `04_checks.sql` | Row counts, unique keys, and every fact row matching its dimensions |
| `05_powerbi_access.sql` | Read-only role for Power BI |
| `06_my_queries.sql` | My queries for three follow-up questions |

**Main finding:** customers who pay quarterly leave at about three times the rate of annual payers (25.1% vs 7.8%). This shows who leaves, not why: quarterly payers may differ in other ways.

**Limit:** 2024 has no leave rate, because the data has no 2025 to compare with.

## Data model

![Star schema](../dashboards/screenshots/model_view.png)

Data: *Dataset of motor insurance portfolio*, Mendeley Data, https://data.mendeley.com/datasets/sw4jmdb2sm/1 (CC BY 4.0).
