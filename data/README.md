# Data

Raw and large intermediate CSVs are excluded from this repository (see `.gitignore`)
to keep the repo size reasonable. This folder contains only the small derived
analysis outputs produced by the notebooks in `/notebooks`:

- `final_scorecard.csv` — regional/category demand, safety stock, and reorder point scorecard
- `model_results.csv` — forecasting model comparison (Naive, SARIMA, Prophet, XGBoost)
- `classification_results.csv` — delivery delay classifier results
- `abc_xyz_classification.csv` — forecast predictability (XYZ) and revenue (ABC) classification
- `processing_summary.csv` — internal order-to-ship processing time by region/category
- `profit_summary.csv` — profit margin by category

## Original data sources

- [Delivery Logistics Dataset — India Multi-Partner](https://www.kaggle.com/datasets/kundanbedmutha/delivery-logistics-dataset-india-multi-partner)
- [Indian Store Data](https://www.kaggle.com/datasets/abuhumzakhan/store-data)

To reproduce this project from scratch, download both datasets from the links
above, place them in this folder, and run the SQL scripts in `/sql` followed by
the notebooks in `/notebooks` in numbered order.
