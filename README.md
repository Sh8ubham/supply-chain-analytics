# Supply Chain Demand Forecasting & Delivery Risk Analytics

An end-to-end supply chain analytics project connecting demand planning to delivery
execution, modeled on the SCOR framework's **Plan** and **Deliver** stages. Built on
two real Indian retail/logistics datasets, using SQL Server, Python, and Power BI.

## Problem

Retail and e-commerce operations lose money two ways: they stock the wrong amount
because regional demand is hard to predict, and they lose customer trust when
delivery can't reliably support what was promised. This project treats both as one
connected system rather than two separate problems — using forecast uncertainty and
delivery reliability together to recommend region- and category-level safety stock
and reorder points.

## Tech Stack

- **SQL Server** — staging → cleaning → star schema → output tables pipeline
- **Python** (pandas, statsmodels, Prophet, XGBoost, scikit-learn) — EDA, forecasting, classification
- **Power BI** — 4-page interactive dashboard

## What's in this repo

```
sql/          SQL Server DDL, cleaning logic, output table scripts
notebooks/    EDA, feature engineering, SARIMA, Prophet, XGBoost, delivery risk model, ABC-XYZ classification
data/         Small derived output CSVs (raw source data excluded — see data/README.md)
powerbi/      Dashboard file, custom theme, background asset
docs/         Dashboard screenshots
```

## Methodology & Key Findings

**Demand forecasting** — Compared a naive baseline, SARIMA, Prophet, and XGBoost
using chronological train/test validation (never random splits, to avoid leakage).
Diagnosed via ADF/ACF/PACF testing that aggregate daily demand has weak
autocorrelation, which SARIMA and Prophet confirmed empirically (both barely beat
the naive baseline). XGBoost, using engineered lag/rolling/calendar features at the
granular region-category level, improved WAPE by ~4 percentage points over its
matching naive baseline (53.7% → 49.8%) — a real, if modest, gain consistent with
the data's genuinely weak underlying signal.

**Safety stock & reorder points** — Combined XGBoost's actual forecast error
(residual standard deviation) with delivery lead-time variability from the separate
logistics dataset, using the standard safety stock formula. Found that
category-level demand uncertainty, not regional delivery risk, is the dominant
driver of safety stock in this data.

**Forecast predictability (XYZ analysis)** — Electric Appliances is consistently
the hardest category to forecast (coefficient of variation up to 0.74) across every
region. Furniture is the most stable category in the East and West (as low as 0.49),
while Household Items is slightly more stable in the North and South. Tested
Pareto/ABC revenue classification, but found revenue nearly uniform (~7% spread)
across all region-category combinations — too flat to meaningfully prioritize
inventory by value alone in this dataset.

**Delivery risk** — Built a classification model to predict delivery delay.
Diagnosed a suspiciously high initial AUC (0.96) and verified it was not leakage,
but a real, dominant effect: delivery mode (Express/Same Day vs Standard/Two Day)
explains nearly all of the predictive power (a delivery-mode-only model reaches
0.90 AUC), because tighter SLA promises leave far less buffer against normal delays.


## Dashboard

4-page Power BI dashboard: Demand Forecasting & Safety Stock, Delivery Risk &
Performance, Regional Supply Chain Scorecard, Forecast Risk & Predictability. See `docs/` for screenshots.

### Demand Forecasting & Safety Stock

![Demand Forecasting & Safety Stock page: forecasted demand and recommended safety stock by region and category, with a model comparison table](docs/Demand%20and%20Safety%20Stock.png)

### Delivery Risk & Performance

![Delivery Risk & Performance page: delay rate by delivery mode, weather condition and delivery partner](docs/Delivery%20Risk%20and%20Performance.png)

### Regional Supply Chain Scorecard

![Regional Supply Chain Scorecard page: forecasted demand, safety stock, reorder point, delay rate and cost by region and category](docs/Regional%20Scorecard.png)

### Forecast Risk & Predictability

![Forecast Risk & Predictability page: coefficient of variation by category, with XYZ and ABC classes](docs/Forecast%20Risk%20and%20Profitability.png)

## Data Sources

- [Delivery Logistics Dataset — India Multi-Partner](https://www.kaggle.com/datasets/kundanbedmutha/delivery-logistics-dataset-india-multi-partner)
- [Indian Store Data](https://www.kaggle.com/datasets/abuhumzakhan/store-data)
