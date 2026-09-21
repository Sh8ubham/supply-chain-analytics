-- ============================================================
-- 01_schema_and_staging.sql
-- Creates the database and raw staging tables, then bulk loads
-- the two source CSVs (Delivery Logistics, Indian Store Data)
-- ============================================================

CREATE DATABASE SupplyChainProject;
GO
USE SupplyChainProject;
GO

-- Staging table: raw delivery data, loose types to avoid import failures
CREATE TABLE Staging_Delivery (
    delivery_id_raw          NVARCHAR(50),
    delivery_partner         NVARCHAR(100),
    package_type             NVARCHAR(100),
    vehicle_type              NVARCHAR(50),
    delivery_mode              NVARCHAR(50),
    region                    NVARCHAR(50),
    weather_condition          NVARCHAR(50),
    distance_km                NVARCHAR(50),
    package_weight_kg           NVARCHAR(50),
    delivery_time_hours_raw     NVARCHAR(50),  -- corrupted timestamp string, fixed in 02_cleaning.sql
    expected_time_hours_raw      NVARCHAR(50),  -- same
    delayed                     NVARCHAR(10),
    delivery_status              NVARCHAR(50),
    delivery_rating               NVARCHAR(10),
    delivery_cost                  NVARCHAR(50)
);
GO

-- Staging table: raw store/order data
CREATE TABLE Staging_StoreData (
    CustomerID          NVARCHAR(50),
    CustomerName         NVARCHAR(100),
    LastName             NVARCHAR(100),
    DateOfBirth          NVARCHAR(50),
    Sales                NVARCHAR(50),
    Yr                   NVARCHAR(10),
    OutletType           NVARCHAR(50),
    CityType             NVARCHAR(50),
    CategoryOfGoods      NVARCHAR(100),
    Region               NVARCHAR(50),
    Country              NVARCHAR(50),
    Segment              NVARCHAR(50),
    SalesDate            NVARCHAR(50),
    OrderID              NVARCHAR(50),
    OrderDate            NVARCHAR(50),
    ShipDate             NVARCHAR(50),
    ShipMode             NVARCHAR(50),
    State                NVARCHAR(100),
    PostalCode           NVARCHAR(20),
    ProductID            NVARCHAR(50),
    SubCategory          NVARCHAR(100),
    ProductName          NVARCHAR(200),
    Quantity             NVARCHAR(20),
    Discount             NVARCHAR(20),
    Profit               NVARCHAR(20)
);
GO

-- Bulk load — adjust file paths to wherever the source CSVs live locally
BULK INSERT Staging_Delivery
FROM 'C:\SupplyChainData\Delivery_Logistics.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001',
    BATCHSIZE = 20000,
    TABLOCK
);
GO

BULK INSERT Staging_StoreData
FROM 'C:\SupplyChainData\store_sales_data.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001',
    BATCHSIZE = 20000,
    TABLOCK
);
GO

-- Verification
SELECT COUNT(*) AS delivery_rows FROM Staging_Delivery;    -- expect 25000
SELECT COUNT(*) AS store_rows FROM Staging_StoreData;       -- expect 100000
