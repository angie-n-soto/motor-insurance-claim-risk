# Who is leaving, and are they profitable?
I loaded 354K motor insurance policy-years into Snowflake, modeled them as a star schema in SQL, and built a one-page Power BI scorecard on top.
![Power BI scorecard](../dashboards/screenshots/retention_scorecard.PNG)
## What I found
- 
**Quarterly payers leave about 3x as often as annual payers** (25.1% vs 7.8%).
- 
**The leave rate nearly doubled in one year**, from 6.1% in 2022 to 11.3% in 2023.
- 
**The customers most likely to stay also cost the most.** Comprehensive policies with no excess have the lowest leave rate (5.0%) and the highest loss ratio (93.9%).
These numbers show who leaves, not why. There is no 2024 leave rate because the data stops before 2025.
## How it's built
![Star schema](../dashboards/screenshots/model_view.PNG)
| File | What it does |
|---|---|
| `01_setup.sql` | Creates the warehouse, database and file stage |
| `02_load.sql` | Loads the raw file (354,140 rows) |
| `03_star_schema.sql` | Builds one fact table and four dimensions |
| `04_checks.sql` | Checks row counts, duplicates and table links |
| `05_powerbi_access.sql` | Gives Power BI read-only access |
| `06_my_queries.sql` | Leave rate by year, driver age, and policy type with payment frequency |
**Tools:** Snowflake, SQL, Power BI, DAX
**Data:** [Dataset of motor insurance portfolio](https://data.mendeley.com/datasets/sw4jmdb2sm/1), Mendeley Data (CC BY 4.0)
