-- Restaurant sales star schema: one fact table, five dimensions. SQL Server.
IF DB_ID('RestaurantOLAP') IS NULL CREATE DATABASE RestaurantOLAP;
GO
USE RestaurantOLAP;
GO

DROP TABLE IF EXISTS dbo.FactSales, dbo.DimCustomer, dbo.DimDate, dbo.DimMenuItem, dbo.DimStore, dbo.DimTime;
GO

CREATE TABLE dbo.DimCustomer (
    CustomerID      INT IDENTITY(1,1) PRIMARY KEY,
    FirstName       VARCHAR(50),
    LastName        VARCHAR(50),
    Gender          VARCHAR(10),
    Age             INT,
    City            VARCHAR(50),
    IsMember        BIT,
    MembershipLevel VARCHAR(20)
);

CREATE TABLE dbo.DimDate (
    DateID      INT PRIMARY KEY,          -- yyyymmdd
    FullDate    DATE NOT NULL,
    DayName     VARCHAR(10),
    DayOfMonth  TINYINT,
    MonthNumber TINYINT,
    MonthName   VARCHAR(10),
    Quarter     TINYINT,
    Year        SMALLINT,
    IsWeekend   BIT
);

CREATE TABLE dbo.DimMenuItem (
    MenuItemID   INT IDENTITY(1,1) PRIMARY KEY,
    ItemName     VARCHAR(100) NOT NULL,
    Category     VARCHAR(50),
    Price        DECIMAL(10,2) NOT NULL,
    Cost         DECIMAL(10,2),
    IsVegetarian BIT
);

CREATE TABLE dbo.DimStore (
    StoreID   INT IDENTITY(1,1) PRIMARY KEY,
    StoreName VARCHAR(100) NOT NULL,
    City      VARCHAR(50),
    State     VARCHAR(50),
    Region    VARCHAR(50)
);

CREATE TABLE dbo.DimTime (
    TimeID      INT PRIMARY KEY,          -- hhmm
    Hour        TINYINT,
    Minute      TINYINT,
    PeriodOfDay VARCHAR(20)
);

-- Grain: one menu item on one order line.
CREATE TABLE dbo.FactSales (
    SalesID           BIGINT IDENTITY(1,1) PRIMARY KEY,
    DateID            INT NOT NULL REFERENCES dbo.DimDate(DateID),
    TimeID            INT NOT NULL REFERENCES dbo.DimTime(TimeID),
    StoreID           INT NOT NULL REFERENCES dbo.DimStore(StoreID),
    CustomerID        INT NULL REFERENCES dbo.DimCustomer(CustomerID),   -- NULL = walk-in, not identified
    MenuItemID        INT NOT NULL REFERENCES dbo.DimMenuItem(MenuItemID),
    OrderType         VARCHAR(20) NOT NULL,
    Quantity          INT NOT NULL,
    UnitPrice         DECIMAL(10,2) NOT NULL,
    TotalAmount       AS (Quantity * UnitPrice) PERSISTED,
    DeliveryTimeMin   INT NULL,                                          -- only for delivery orders
    OrderAccuracyFlag BIT NULL
);
GO

CREATE INDEX IX_FactSales_Date  ON dbo.FactSales(DateID)  INCLUDE (StoreID, MenuItemID, Quantity, UnitPrice);
CREATE INDEX IX_FactSales_Store ON dbo.FactSales(StoreID) INCLUDE (DateID, Quantity, UnitPrice);
GO
