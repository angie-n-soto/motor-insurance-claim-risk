# Motor Insurance Claim Risk

[![CI](https://github.com/angie-n-soto/motor-insurance-claim-risk/actions/workflows/ci.yml/badge.svg)](https://github.com/angie-n-soto/motor-insurance-claim-risk/actions/workflows/ci.yml)

Predicts the probability that a motor insurance policy has at least one claim in a year, with per-prediction explanations (SHAP), served through a FastAPI app in Docker.

**🔗 Live demo: https://motor-insurance-claim-risk.onrender.com** (API docs at [/docs](https://motor-insurance-claim-risk.onrender.com/docs)). Free hosting: the first load after 15 idle minutes takes about a minute to wake up.

Full results: [reports/RESULTS.md](reports/RESULTS.md) · Plan and decisions: [PROJECT_PLAN.md](PROJECT_PLAN.md) · SQL analyses (DuckDB): [sql/README.md](sql/README.md) · dbt star schema: [dbt/README.md](dbt/README.md) · Power BI prep: [dashboards/powerbi/](dashboards/powerbi/README.md)

**📊 Power BI scorecard on Snowflake:** [Who is leaving, and are they profitable?](snowflake/README.md)

**Headline (test year 2024, unseen):** the riskiest 10% of policies claimed 33.9% of the time vs 2.4% for the safest 10%. PR-AUC 0.281 vs 0.264 for ranking by the insurer's own premium; well calibrated (15.1% predicted vs 15.1% actual).

**SQL findings ([sql/README.md](sql/README.md)):** quarterly payers leave at 3× the rate of annual payers (25.1% vs 7.8%); customers with two claim years in a row claim again 2.1× as often (33.6% vs 16.2%); comprehensive no-excess cover pays out 95% of its premium in claims vs 70% for the portfolio.

## Data
Mendeley Data: *Dataset of motor insurance portfolio*, https://data.mendeley.com/datasets/sw4jmdb2sm/1 (CC BY 4.0).
Not committed to the repo. Download it and save it as `data/raw/motor_portfolio.csv`.

## Setup
```bash
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
```

## Tests
```bash
pip install -r requirements-dev.txt
ruff check .
pytest
```
The tests never touch the real data. They use a synthetic, fixed-seed file with the raw column layout
([tests/fixtures/policies_sample.csv](tests/fixtures/policies_sample.csv), regenerate with
`python tests/fixtures/make_fixture.py`) and the committed model. CI runs lint and tests on every push and pull request.
