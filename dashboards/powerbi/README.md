# Power BI on the dbt star schema (build kit)

Looking for the finished dashboard? The one-page scorecard, *Who is leaving, and are they
profitable?*, runs on Snowflake: see [snowflake/README.md](../../snowflake/README.md).

This folder is a separate, not-yet-built plan: everything needed to build a three-page report by
hand in Power BI Desktop (Windows) on the dbt star schema.

| File | What |
|---|---|
| [export_for_powerbi.py](export_for_powerbi.py) | Writes the star schema (`fct_policy_year`, `dim_*`) and the 2024 model scores (`fct_scores`, with deciles) as CSVs |
| [BUILD-GUIDE.md](BUILD-GUIDE.md) | Click-by-click: import, types, relationships, measures, the three pages, screenshots |
| [MEASURES.md](MEASURES.md) | DAX: claim rate, exposure-weighted claim rate, frequency, lift vs average, price vs risk index, YoY, retention, decile lift |
| [LAYOUT.md](LAYOUT.md) | Wireframes of the three pages |

```bash
# after `dbt build` (dbt/README.md) and, for page 3, python -m sql.load + python -m sql.export_scores
python dashboards/powerbi/export_for_powerbi.py
```

The CSVs are row-level data, so the output folders (`data/`, and `data_synthetic/` when the dbt
build read the synthetic fixture) are git-ignored, as is any `.pbix`. `SOURCE.txt` in the output
folder says which data the export came from. CI runs the export on the synthetic fixture after `dbt build`.
