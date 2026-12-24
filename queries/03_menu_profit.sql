-- Which dishes make the most profit, not just the most sales?
WITH Items AS (
    SELECT m.ItemName, m.Category,
           SUM(f.Quantity) AS Sold,
           SUM(f.TotalAmount) AS Revenue,
           SUM(f.Quantity * (f.UnitPrice - m.Cost)) AS Profit
    FROM dbo.FactSales f
    JOIN dbo.DimMenuItem m ON m.MenuItemID = f.MenuItemID
    GROUP BY m.ItemName, m.Category
)
SELECT ItemName, Category, Sold, Revenue, Profit,
       CAST(100.0 * Profit / Revenue AS DECIMAL(5,1)) AS MarginPct,
       RANK() OVER (ORDER BY Revenue DESC) AS RevenueRank,
       RANK() OVER (ORDER BY Profit DESC) AS ProfitRank
FROM Items
ORDER BY ProfitRank;
