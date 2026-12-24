-- Are members worth more than other known customers? Walk-ins have no customer, so they are left out.
SELECT COALESCE(NULLIF(c.MembershipLevel, 'None'), 'Not a member') AS Membership,
       COUNT(DISTINCT c.CustomerID) AS Customers,
       SUM(f.TotalAmount) AS Revenue,
       CAST(SUM(f.TotalAmount) / COUNT(DISTINCT c.CustomerID) AS DECIMAL(10,2)) AS RevenuePerCustomer
FROM dbo.FactSales f
JOIN dbo.DimCustomer c ON c.CustomerID = f.CustomerID
GROUP BY c.MembershipLevel
ORDER BY RevenuePerCustomer DESC;
