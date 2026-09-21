-- ============================================================
-- 03_output_tables.sql
-- Documents the output tables that close the loop:
-- SQL Server -> Python (modeling) -> back into SQL Server -> Power BI.
--
-- These tables were populated by importing derived CSVs produced by
-- the notebooks in /notebooks (via SSMS Import Flat File), not by
-- INSERT statements against other SQL tables, since the modeling and
-- feature engineering steps happen in Python. Schemas are documented
-- here for reference and reproducibility.
-- ============================================================

USE SupplyChainProject;
GO

-- Produced by: notebooks/xgboost.ipynb (safety stock / reorder point calc)
-- Source file: data/final_scorecard.csv
CREATE TABLE Output_Scorecard (
    Region                  NVARCHAR(50),
    Category                NVARCHAR(100),
    forecasted_demand       FLOAT,
    demand_std               FLOAT,
    avg_lead_time             FLOAT,
    lead_time_std              FLOAT,
    avg_lead_time_days          FLOAT,
    lead_time_std_days           FLOAT,
    safety_stock                  FLOAT,
    reorder_point                  FLOAT,
    delay_rate                       FLOAT,
    avg_cost                          FLOAT
);
GO

-- Produced by: notebooks/naivebaseline_and_sarima.ipynb, prophet.ipynb, xgboost.ipynb
-- Source file: data/model_results.csv
CREATE TABLE Output_ModelResults (
    model         NVARCHAR(100),
    WAPE           FLOAT,
    MAE             FLOAT,
    RMSE             FLOAT,
    granularity        NVARCHAR(20)
);
GO

-- Produced by: notebooks/delivery_risk_model.ipynb
-- Source file: data/classification_results.csv
CREATE TABLE Output_ClassificationResults (
    model              NVARCHAR(100),
    AUC                 FLOAT,
    precision_delayed     FLOAT,
    recall_delayed          FLOAT
);
GO

-- Produced by: notebooks/abc_xyz_classification.ipynb
-- Source file: data/abc_xyz_classification.csv
CREATE TABLE Output_ABCXYZ (
    Region                NVARCHAR(50),
    Category              NVARCHAR(100),
    forecasted_demand     FLOAT,
    demand_std              FLOAT,
    CoV                       FLOAT,
    XYZ_class                  NVARCHAR(5),
    CategoryOfGoods              NVARCHAR(100),
    total_sales                    FLOAT,
    ABC_class                        NVARCHAR(5),
    combined_class                    NVARCHAR(5)
);
GO

-- Verification
SELECT COUNT(*) FROM Output_Scorecard;              -- expect 12
SELECT COUNT(*) FROM Output_ModelResults;            -- expect 7
SELECT COUNT(*) FROM Output_ClassificationResults;    -- expect 2
SELECT COUNT(*) FROM Output_ABCXYZ;                    -- expect 12
