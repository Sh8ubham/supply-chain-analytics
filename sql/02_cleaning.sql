-- ============================================================
-- 02_cleaning.sql
-- Cleans and transforms staging data into star-schema-ready
-- tables. Fixes two real data quality issues found in the
-- source: a non-unique delivery_id, and delivery/expected
-- hour columns corrupted into fake epoch timestamps during
-- the source file's original export.
-- ============================================================

USE SupplyChainProject;
GO

-- ============ CLEANED DELIVERY ============
CREATE TABLE Cleaned_Delivery (
    delivery_key         INT IDENTITY(1,1) PRIMARY KEY,  -- surrogate key; delivery_id_raw was not unique
    delivery_partner      NVARCHAR(100),
    package_type          NVARCHAR(100),
    vehicle_type          NVARCHAR(50),
    delivery_mode          NVARCHAR(50),
    region                NVARCHAR(50),
    weather_condition      NVARCHAR(50),
    distance_km            FLOAT,
    package_weight_kg      FLOAT,
    delivery_time_hours    INT,
    expected_time_hours    INT,
    delayed                BIT,
    delivery_status        NVARCHAR(50),
    delivery_rating        INT,
    delivery_cost          FLOAT
);
GO

INSERT INTO Cleaned_Delivery
    (delivery_partner, package_type, vehicle_type, delivery_mode, region,
     weather_condition, distance_km, package_weight_kg,
     delivery_time_hours, expected_time_hours, delayed,
     delivery_status, delivery_rating, delivery_cost)
SELECT
    delivery_partner,
    package_type,
    vehicle_type,
    delivery_mode,
    LOWER(LTRIM(RTRIM(region))),
    weather_condition,
    TRY_CAST(distance_km AS FLOAT),
    TRY_CAST(package_weight_kg AS FLOAT),
    -- Source values were corrupted into strings like '1970-01-01 00:00:00.000000008' —
    -- the real hour value is the digits after the decimal point. Extracted and
    -- validated against the 'delayed' flag before trusting this fix.
    TRY_CAST(SUBSTRING(delivery_time_hours_raw, CHARINDEX('.', delivery_time_hours_raw)+1, 20) AS INT),
    TRY_CAST(SUBSTRING(expected_time_hours_raw, CHARINDEX('.', expected_time_hours_raw)+1, 20) AS INT),
    CASE WHEN LOWER(delayed) = 'yes' THEN 1 ELSE 0 END,
    delivery_status,
    TRY_CAST(delivery_rating AS INT),
    TRY_CAST(delivery_cost AS FLOAT)
FROM Staging_Delivery;
GO

-- ============ CLEANED STORE DATA ============
-- Scoped to non-perishable categories only (Furniture, Electric Appliances,
-- Household Items) — perishable categories (Fast Food, Dairy, Fruits &
-- Vegetables) were excluded because the safety stock / EOQ framework used
-- later assumes non-spoiling inventory, which doesn't hold for perishables.
CREATE TABLE Cleaned_StoreData (
    order_key         INT IDENTITY(1,1) PRIMARY KEY,
    OrderID            NVARCHAR(50),
    OrderDate          DATE,
    ShipDate           DATE,
    ShipMode           NVARCHAR(50),
    Region             NVARCHAR(50),
    State              NVARCHAR(100),
    CityType           NVARCHAR(50),
    CategoryOfGoods    NVARCHAR(100),
    SubCategory        NVARCHAR(100),
    ProductName        NVARCHAR(200),
    Quantity           INT,
    Sales              FLOAT,
    Discount           FLOAT,
    Profit             FLOAT
);
GO

INSERT INTO Cleaned_StoreData
    (OrderID, OrderDate, ShipDate, ShipMode, Region, State, CityType,
     CategoryOfGoods, SubCategory, ProductName, Quantity, Sales, Discount, Profit)
SELECT
    OrderID,
    TRY_CONVERT(DATE, OrderDate, 23),
    TRY_CONVERT(DATE, ShipDate, 23),
    ShipMode,
    LOWER(LTRIM(RTRIM(Region))),
    State,
    CityType,
    CategoryOfGoods,
    SubCategory,
    ProductName,
    TRY_CAST(Quantity AS INT),
    TRY_CAST(Sales AS FLOAT),
    TRY_CAST(Discount AS FLOAT),
    TRY_CAST(Profit AS FLOAT)
FROM Staging_StoreData
WHERE CategoryOfGoods IN ('Furniture', 'Electric Appliances', 'Household Items');
GO

-- Verification
SELECT COUNT(*) FROM Cleaned_Delivery;
SELECT COUNT(*) FROM Cleaned_StoreData;
SELECT COUNT(*) AS null_hours FROM Cleaned_Delivery WHERE delivery_time_hours IS NULL;
SELECT COUNT(*) AS null_dates FROM Cleaned_StoreData WHERE OrderDate IS NULL;
