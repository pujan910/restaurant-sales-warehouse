-- Which stores lead each region, and what share of the region's revenue do they bring in?
SELECT s.Region, s.City + ' - ' + s.StoreName AS Store,
       SUM(f.TotalAmount) AS Revenue,
       RANK() OVER (PARTITION BY s.Region ORDER BY SUM(f.TotalAmount) DESC) AS RegionRank,
       CAST(100.0 * SUM(f.TotalAmount) / SUM(SUM(f.TotalAmount)) OVER (PARTITION BY s.Region)
            AS DECIMAL(5,1)) AS PctOfRegion
FROM dbo.FactSales f
JOIN dbo.DimStore s ON s.StoreID = f.StoreID
GROUP BY s.Region, s.City, s.StoreName
ORDER BY s.Region, RegionRank;
