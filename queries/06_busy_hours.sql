-- When should each store add staff? The three busiest hours per store on weekends.
WITH Hourly AS (
    SELECT s.City + ' - ' + s.StoreName AS Store, t.Hour, COUNT(*) AS LinesSold,
           ROW_NUMBER() OVER (PARTITION BY s.StoreID ORDER BY COUNT(*) DESC, t.Hour) AS rn
    FROM dbo.FactSales f
    JOIN dbo.DimStore s ON s.StoreID = f.StoreID
    JOIN dbo.DimTime t ON t.TimeID = f.TimeID
    JOIN dbo.DimDate d ON d.DateID = f.DateID
    WHERE d.IsWeekend = 1
    GROUP BY s.StoreID, s.City, s.StoreName, t.Hour
)
SELECT Store, Hour, LinesSold FROM Hourly WHERE rn <= 3 ORDER BY Store, rn;
