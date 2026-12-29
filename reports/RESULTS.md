# Results log

What the pipeline found, and why each number matters. Regenerate everything with:

```bash
python -m src.clean
python -m src.train
python -m src.explain
python -m src.percentiles
```

Raw numbers live in [metrics.json](metrics.json); plots in [figures/](figures/).

---

## 1. Data after cleaning (`src/clean.py`)

| Split | Years | Rows | Claim rate |
|---|---|---|---|
| Train | 2022–2023 | 186,006 | 13.6% |
| Test | 2024 | 168,085 | 15.1% |

- Raw data is 354,140 rows. Exactly 49 rows (those with zero exposure) were dropped; nothing else was lost.
- The claim rate by prior-year history matches the EDA:

| `prev_year_claim` | Train | Test |
|---|---|---|
| yes | 24.5% | 25.5% |
| no | 17.4% | 17.3% |
| no_history | 11.2% | 9.5% |

**Limitation:** every 2022 row is `no_history` because the dataset starts in 2022, not because those insureds are new. In train that category mixes new customers with renewals; in 2024 it means genuinely new customers.

## 2. Model performance (`src/train.py`)

**Model selection.** 5-fold `GroupKFold` by insured on 2022–23, scored by PR-AUC:
- XGBoost: 0.253 ± 0.007
- Logistic regression: 0.248 ± 0.004

XGBoost was selected. The 2024 test set was not used to choose the model.

**Test year 2024 (scored once):**

| Model | PR-AUC | ROC-AUC | Top-decile lift | Top vs bottom decile | Brier |
|---|---|---|---|---|---|
| Base rate (13.6% for all) | 0.151 | 0.500 | — | — | 0.129 |
| Insurer's earned premium | 0.264 | 0.678 | 2.11× | 13.7× | — |
| Logistic regression | 0.269 | 0.679 | 2.16× | 11.4× | 0.122 |
| **XGBoost (deployed)** | **0.281** | **0.686** | **2.24×** | **13.9×** | **0.121** |

**Decile lift** ([decile_lift.png](figures/decile_lift.png)): the riskiest 10% of 2024 policies claimed **33.9%** of the time and the safest 10% claimed **2.4%**. The model never saw 2024 data.

**Calibration** ([calibration.png](figures/calibration.png)): mean predicted 15.1% vs actual 15.1% on 2024. The claim rate rose from 13.6% in train, but the predictions still track it. A likely reason: 2024 has proportionally fewer `no_history` policies, and the model already knows they claim less.

**How to read it**
- A ROC-AUC around 0.69 is typical for claim occurrence, because whether a claim happens is partly luck.
- The model ranks risk slightly better than the insurer's premium. But premiums price claim *cost*, not occurrence, and include business constraints. So this isn't "beating the actuaries". It suggests prior-year claim history may be underused in pricing.
- Not tuned. XGBoost uses fixed conservative settings (500 trees, learning rate 0.05, depth 5, 0.8 subsampling).

## 3. Explainability (`src/explain.py`)

SHAP values are summed back from one-hot columns to the original features. A per-row check confirms they add up exactly to the model's prediction (max error 4e-7).

**Global importance** (mean |SHAP|, log-odds; [shap_importance.png](figures/shap_importance.png)):

| Feature | Importance | Feature | Importance |
|---|---|---|---|
| total_exposure | 0.496 | fuel_type | 0.063 |
| policy_type | 0.232 | circulation_area | 0.045 |
| prev_year_claim | 0.119 | driver_age | 0.045 |
| payment_frequency | 0.083 | vehicle_brand | 0.037 |
| vehicle_value | 0.069 | bonus_score | 0.017 |
| years_licensed | 0.065 | business_type | 0.007 |

**Sanity check against insurance intuition** ([shap_effects.png](figures/shap_effects.png)):

- **Exposure:** less time insured means less risk (−1.37 log-odds for under 0.41 years). Expected.
- **Policy type reflects coverage breadth, not driver risk.** The target counts any claim, so wider coverage creates more ways to claim:
  - TP (liability only): −0.82
  - CC: −0.16
  - COMP_E (comprehensive with excess): +0.26
  - COMP_N (comprehensive, no excess): +0.85

  Comprehensive without an excess vs with one is moral hazard: a deductible discourages small claims.
- **Prior-year claim:** yes +0.40, no +0.11, no_history −0.07. SHAP compares against the average policy, and that average includes many low-risk `no_history` rows. So "no" still sits above it.
- **Years licensed:** risk falls steadily with experience, from +0.10 at 16 years or less to −0.10 at 38 or more. Driver age alone is weak and noisy. The renamed column (it was mislabeled `vehicle_age`) is more useful than age.
- **Missing fuel type:** +0.18. This confirms the decision to keep "missing" as its own category.
- **Bonus score:** weak, because about 96% of policies have score G and `prev_year_claim` already carries claim history.

**For the API:** `top_reasons()` leaves out `total_exposure`. The API fixes exposure at a full year, so it would top every explanation without saying anything about the policy.

---

## 4. What the data check found

The numbers in the code comments point to this table. The full analysis is in [the notebook](../notebooks/01_eda.ipynb).

| # | Finding | Evidence | What I did about it |
|---|---------|----------|---------------------|
| 1 | **`vehicle_age` is mislabeled.** It holds *years licensed* (driver_age − age when licensed), even though the data dictionary says "vehicle age". | Matches `driver_age − age_driving_licence` within ±1 year in 99.9% of rows; correlates 0.86 with driver age but only 0.06 with vehicle value; 15% of rows would be vehicles 40+ years old, with the same brand mix as the rest of the portfolio; all 392 drivers licensed this year have a `vehicle_age` of exactly 0. | Renamed to `years_licensed` in the cleaning step. The data has no true vehicle age, which is a limitation. |
| 2 | **`age_driving_licence` looks like the age when licensed, not the year** (the data dictionary says "year"). | Values are 0–80 with a median of 20, not years like 2004. | Renamed to `licence_age`. Values under 16 (57 rows) are data errors, so they are set to missing. |
| 3 | **20 columns are outcome information** (`*_claims`, `*_incurred`). | They are the claims themselves. | Drop them all from features. `total_claims` is used only to build the target. |
| 4 | **`policy_status` (Active/Cancelled) is recorded "at time of analysis".** | That is *after* the policy year. Cancelled policies have lower exposure. | Drop it: it's target leakage (information from the future). |
| 5 | **Exposure strongly drives the claim rate.** | Claim rate is 3.3% at ≤0.25 yr exposure vs 19.3% at a full year. 42% of rows cover less than a full year. | Use `total_exposure` as a feature (not a filter). The API fixes it at 1.0, meaning "probability of a claim over a full year". Drop the 49 rows with 0 exposure. |
| 6 | **Premiums are earned, pro-rated by exposure.** | `total_premium` correlates 0.60 with exposure. | Exclude premiums from model features. Use them for a benchmark instead: *does our model rank risk better than the insurer's own price?* |
| 7 | **Prior-year claims are highly predictive.** | Claim rate is 25.2% after a claim year, 17.4% after a clean year, and 10.7% with no history. | Engineer a lagged feature, `prev_year_claim` ∈ {yes, no, no_history}, built only from the *previous* row of the same insured. |
| 8 | Missing values are small. | `fuel_type` 1,287; `vehicle_value` 513; 2 each in two age columns. Missing `fuel_type` has a 21% claim rate vs 14% overall. | Categorical: add an explicit `"missing"` category (the missingness carries signal). Numeric: median impute inside the pipeline. |
| 9 | 8,543 policies have claims but €0 incurred. | Claims closed without payment. | Keep them as positives (a claim was *reported*). Document it. |
| 10 | Claim rate rises by year (13.0% → 14.0% → 15.1%). | | This is drift, and it's another reason to test on a later year (below). |

## 5. Key decisions

- **Test on a later year.** The model trains on 2022 and 2023 and is tested on 2024, because an insurer predicts next year from past years. A random split would hide how risk changes over time.
- **Keep the same customer together.** In cross-validation, one customer's rows are never split between training and validation.
- **No resampling.** 14% of policies have a claim, which is only a moderate imbalance. Resampling would distort the probabilities the demo shows.
- **Compare with simple options first.** The model is measured against the average rate, the insurer's own premium and logistic regression.

## 6. What I would do next

- Get more data on young drivers. Only 216 training policies belong to drivers under 23, and the model's scores are unstable at those ages.
- Model how many claims to expect and how much they cost, not only whether one happens.
- Use a customer's full history instead of only last year.
- Review whether the model is fair across age groups.
