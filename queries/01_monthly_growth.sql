-- Is revenue growing? Monthly revenue, change from the month before, and running total for the year.
WITH Monthly AS (
    SELECT d.Year, d.MonthNumber, SUM(f.TotalAmount) AS Revenue
    FROM dbo.FactSales f
    JOIN dbo.DimDate d ON d.DateID = f.DateID
    GROUP BY d.Year, d.MonthNumber
)
SELECT Year, MonthNumber, Revenue,
       CAST(100.0 * (Revenue - LAG(Revenue) OVER (ORDER BY Year, MonthNumber))
            / LAG(Revenue) OVER (ORDER BY Year, MonthNumber) AS DECIMAL(6,1)) AS PctChange,
       SUM(Revenue) OVER (PARTITION BY Year ORDER BY MonthNumber ROWS UNBOUNDED PRECEDING) AS YearToDate
FROM Monthly
ORDER BY Year, MonthNumber;
