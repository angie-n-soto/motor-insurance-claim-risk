"""Save how the model's scores are spread across the 2024 customers.

Run from the repo root (after python -m src.train):
    python -m src.percentiles

Writes models/score_percentiles.json: the 0th to 100th percentile of the
predicted full-year claim probability. The demo uses it to say "riskier than
72% of customers". It holds 101 summary numbers and no customer data.
"""

import json
from pathlib import Path

import numpy as np
import pandas as pd

from src.clean import OUT_DIR, ROOT
from src.explain import load_model

PERCENTILES_PATH = ROOT / "models" / "score_percentiles.json"


def load_percentiles(path: Path = PERCENTILES_PATH) -> list[float]:
    return json.loads(path.read_text(encoding="utf-8"))["percentiles"]


def riskier_than(probability: float, percentiles: list[float]) -> int:
    """Percent of 2024 customers with a lower score, as a whole number from 0 to 100."""
    return round(float(np.interp(probability, percentiles, range(101))))


def main() -> None:
    bundle = load_model()
    test = pd.read_parquet(OUT_DIR / "test.parquet")
    # The demo always asks about a full year, so score everyone on a full year.
    X = test[bundle["features"]].assign(total_exposure=1.0)
    scores = bundle["pipeline"].predict_proba(X)[:, 1]
    percentiles = np.round(np.percentile(scores, range(101)), 4).tolist()
    PERCENTILES_PATH.write_text(
        json.dumps({"scored_on": "2024 test year, full-year exposure", "percentiles": percentiles}) + "\n",
        encoding="utf-8",
    )
    print(f"Saved {PERCENTILES_PATH.relative_to(ROOT)} (median {percentiles[50]:.1%})")


if __name__ == "__main__":
    main()
