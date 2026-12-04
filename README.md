# Apparel Commerce Analytics

End-to-end analytics project on an apparel e-commerce dataset: **BigQuery + dbt star schema → statistical analysis in Python → Looker Studio dashboard → business memo.**

🔗 **[Live dashboard (Looker Studio)](https://lookerstudio.google.com/reporting/8861ce23-934b-45ba-b20e-8647f190e288)** · 📄 **[Insight memo](docs/insight_memo.md)** · 🗂️ **[Data dictionary](docs/data_dictionary.md)**

![Executive dashboard](images/dashboard_executive.png)

---

## Key findings

| # | Business question | Finding | Recommended action |
|---|---|---|---|
| 1 | Which categories/brands actually drive margin? | Jeans is the #2 revenue category but only 46.5% GM (avg 51.9%); all big denim brands sit below average | Renegotiate cost / cut discounts on denim → **+~$50K margin** |
| 2 | Which products have abnormal returns, and what does it cost? | Returns wipe out **$547K margin (~13%)**, but rates are flat across categories (14–16%, χ² p = 0.94) | Fix returns system-wide (size guide, product info) → **~$70K per −2 pts** |
| 3 | Which acquisition channel brings loyal customers? | 90-day repeat rate is 6.4–7.5% across channels, **not significant** (p = 0.099); most churn happens in month 1 | Judge channels on CAC, invest in first-30-day retention |
| 4 | Where do sessions drop off? | Product → cart 63.0%, **cart → purchase only 41.3%**, same pattern for every traffic source | Fix checkout / cart-abandonment → **+~$1.2M sales** at +5 pts |
| 5 | Which distribution center is slowest? | All 10 DCs within 0.09 days of each other (ship → deliver 2.46–2.55 days) | Delivery speed is not a priority |

> The dataset is synthetic, so many segments look nearly identical. Every difference was tested statistically before being reported as a finding.

## Architecture

```mermaid
flowchart LR
    A[bigquery-public-data<br/>thelook_ecommerce] --> C
    B[Python: holidays lib<br/>ingestion/load_holidays.py] --> R[(raw.public_holidays)] --> C
    subgraph dbt [dbt on BigQuery]
        C[staging<br/>7 views] --> D[intermediate<br/>2 views] --> E[marts<br/>3 dims + 2 facts] --> F[reporting<br/>rpt_order_items, rpt_sessions]
    end
    E --> N[Colab notebooks<br/>stats + charts]
    F --> L[Looker Studio<br/>2-page dashboard]
    N --> M[Insight memo]
    L --> M
```

![dbt lineage](images/dbt_lineage.png)

## Data model

Star schema at two grains:

| Model | Grain | Description |
|---|---|---|
| `fct_order_items` | 1 row per order item | revenue, cost, margin, status flags, processing & delivery days |
| `fct_sessions` | 1 row per web session | funnel flags (product / cart / purchase), traffic source, browser |
| `dim_customers` | 1 row per customer | acquisition channel, cohort month, 90-day repeat flag, lifetime value |
| `dim_products` | 1 row per product | category, brand, department, distribution center |
| `dim_date` | 1 row per day | calendar attributes + public holidays for 6 countries |

**Data quality:** 88 dbt tests (all passing): unique, not_null, relationships, accepted_values + custom singular tests such as status-vs-timestamp consistency, delivery-after-shipping, no fan-out after joins, and no rows after the cut-off date.

**Fixed analysis window:** 2019-01-01 to 2026-11-30. The source regenerates daily and contains future-dated rows, so a fixed cut-off (`cutoff_date` dbt var) keeps results reproducible. See [data profile](docs/data_profile.md).

## Analysis

| Notebook | Questions | Methods |
|---|---|---|
| [`09_margin_returns.ipynb`](notebooks/09_margin_returns.ipynb) | Q1, Q2 | revenue-vs-margin quadrant, chi-square test, binomial z-score for brand outliers |
| [`10_retention_funnel.ipynb`](notebooks/10_retention_funnel.ipynb) | Q3, Q4 | cohort retention heatmap, right-censoring handling, two-proportion z-test, funnel by source |

| | |
|---|---|
| ![Category quadrant](images/q1_category_quadrant.png) | ![Cohort retention](images/q3_cohort_retention.png) |

## Dashboard

Two pages in Looker Studio, built on the dbt reporting models:
- **Executive Overview:** 6 KPIs, monthly revenue & GM trend, category and channel breakdown
- **Deep Dive:** brand margin table, return rate by category, session funnel by traffic source, DC performance

Details and metric formulas: [`dashboard/README.md`](dashboard/README.md)

![Deep dive dashboard](images/dashboard_deep_dive.png)

## Tech stack

**BigQuery** (sandbox) · **dbt-core 1.12 + dbt-bigquery** · **Python** (pandas, NumPy, SciPy, matplotlib, google-cloud-bigquery) · **Google Colab** · **Looker Studio** · **Git/GitHub**

## Repository structure

```
apparel-commerce-analytics/
├── apparel_commerce/        # dbt project
│   ├── models/
│   │   ├── staging/         # 1:1 cleaned sources (views)
│   │   ├── intermediate/    # enriched order items, sessionized events
│   │   └── marts/           # star schema + reporting tables
│   └── tests/               # singular data tests
├── ingestion/               # Python loader for public holidays
├── notebooks/               # analysis (Colab)
├── sql/                     # profiling queries
├── dashboard/               # dashboard docs + link
├── docs/                    # business questions, data profile, dictionary, memo
└── images/                  # screenshots and charts
```

## How to reproduce

Requires a GCP project with BigQuery (the free sandbox works) and Python 3.12.

```powershell
git clone https://github.com/Darhan1111/apparel-commerce-analytics.git
cd apparel-commerce-analytics
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
gcloud auth application-default login
python ingestion/load_holidays.py
cd apparel_commerce
dbt build                 # dev dataset
dbt build --target prod   # analytics dataset used by the dashboard
```

Set your own GCP project in `~/.dbt/profiles.yml` (profile `apparel_commerce`, method `oauth`, location `US`).

**Sandbox note:** BigQuery sandbox tables expire after 60 days and DML is not allowed, so every model is a `view` or `table` (no incremental models). If the dashboard is empty, re-run `dbt build --target prod`.

## Limitations

- Synthetic data: patterns are much more uniform than real e-commerce data.
- Margin uses standard product cost only (no discounts, shipping, taxes or acquisition cost).
- Impact estimates are rough, full-period sizings and should be validated with experiments.

---

**Darhan** · Data Analyst → Analytics Engineer · [GitHub](https://github.com/Darhan1111)
