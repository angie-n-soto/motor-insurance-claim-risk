# Motor Insurance Claim Risk

[![CI](https://github.com/angie-n-soto/motor-insurance-claim-risk/actions/workflows/ci.yml/badge.svg)](https://github.com/angie-n-soto/motor-insurance-claim-risk/actions/workflows/ci.yml)

Which car insurance customers leave, which ones file claims, and are they profitable? I answered these questions with 354K policy-years from a Spanish insurer, using Snowflake, Power BI and a machine learning model.

**[Try the live demo](https://motor-insurance-claim-risk.onrender.com)** (free hosting, so the first load can take about a minute) · **[See the Snowflake and Power BI work](snowflake/README.md)**

![Power BI scorecard](dashboards/screenshots/retention_scorecard.PNG)

## What I found

- **Quarterly payers leave about 3x as often as annual payers** (25.1% vs 7.8%).
- **The customers most likely to stay also cost the most.** Comprehensive policies with no excess have the lowest leave rate (5.0%), but 93.9% of their premium goes to claims.
- **Past claims point to future claims.** Customers with a claim in both 2022 and 2023 claimed again in 2024 twice as often as those with none (33.6% vs 16.2%).

These numbers show who leaves and who claims, not why.

## The claim risk model

The model estimates the chance that a customer files a claim in the next year. I trained it on 2022 and 2023 and tested it on 2024, which it had never seen.

- The riskiest 10% of policies claimed **33.9%** of the time. The safest 10% claimed **2.4%**.
- It predicted a 15.1% claim rate for 2024, and the actual rate was 15.1%.
- It ranked risk slightly better than the insurer's own premium (PR-AUC 0.281 vs 0.264).

![Live demo](dashboards/screenshots/demo.png)

The method, limits and key decisions are in [the results page](reports/RESULTS.md).

## What's in this repo

| Folder | What it holds |
|---|---|
| [snowflake/](snowflake/README.md) | Star schema, checks and business questions in SQL, plus the Power BI scorecard |
| [dbt/](dbt/README.md) | The star schema as dbt models with automated tests, run locally on DuckDB |
| [notebooks/](notebooks/01_eda.ipynb) | First look at the data |
| [src/](src) | Data cleaning, model training, and the demo app and API |
| [reports/](reports/RESULTS.md) | Model results, charts and decisions |
| [tests/](tests) | Tests that run on every change |

**Tools:** Snowflake · SQL · Power BI · DAX · dbt · Python · XGBoost · SHAP · FastAPI · Docker

## Run it yourself

```bash
python -m venv .venv
.venv\Scripts\activate              # Mac or Linux: source .venv/bin/activate
pip install -r requirements-dev.txt
uvicorn src.api:app                 # runs the demo at http://127.0.0.1:8000
pytest                              # runs the tests on made-up data
```

To retrain the model, download the dataset below, save it as `data/raw/motor_portfolio.csv`, then run `python -m src.clean`, `python -m src.train` and `python -m src.percentiles`.

## Data

[Dataset of motor insurance portfolio](https://data.mendeley.com/datasets/sw4jmdb2sm/1), Mendeley Data (CC BY 4.0). The data isn't stored in this repo.
