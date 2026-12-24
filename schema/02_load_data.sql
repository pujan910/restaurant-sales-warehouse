-- Load the CSV files, which docker-compose mounts at /data.
USE RestaurantOLAP;
GO
SET NOCOUNT ON;

BULK INSERT dbo.DimStore    FROM '/data/DimStore.csv'    WITH (FORMAT='CSV', FIRSTROW=2, KEEPIDENTITY, ROWTERMINATOR='0x0a');
BULK INSERT dbo.DimMenuItem FROM '/data/DimMenuItem.csv' WITH (FORMAT='CSV', FIRSTROW=2, KEEPIDENTITY, ROWTERMINATOR='0x0a');
BULK INSERT dbo.DimCustomer FROM '/data/DimCustomer.csv' WITH (FORMAT='CSV', FIRSTROW=2, KEEPIDENTITY, ROWTERMINATOR='0x0a');
BULK INSERT dbo.DimDate     FROM '/data/DimDate.csv'     WITH (FORMAT='CSV', FIRSTROW=2, ROWTERMINATOR='0x0a');
BULK INSERT dbo.DimTime     FROM '/data/DimTime.csv'     WITH (FORMAT='CSV', FIRSTROW=2, ROWTERMINATOR='0x0a');
GO

-- TotalAmount is computed by the table, so load through a view that leaves it out.
CREATE OR ALTER VIEW dbo.vFactSalesLoad AS
SELECT SalesID, DateID, TimeID, StoreID, CustomerID, MenuItemID, OrderType, Quantity, UnitPrice,
       DeliveryTimeMin, OrderAccuracyFlag
FROM dbo.FactSales;
GO
BULK INSERT dbo.vFactSalesLoad FROM '/data/FactSales.csv'
WITH (FORMAT='CSV', FIRSTROW=2, KEEPIDENTITY, KEEPNULLS, CHECK_CONSTRAINTS, ROWTERMINATOR='0x0a');
DROP VIEW dbo.vFactSalesLoad;
GO
SELECT COUNT(*) AS SalesLoaded, SUM(TotalAmount) AS Revenue FROM dbo.FactSales;
GO
