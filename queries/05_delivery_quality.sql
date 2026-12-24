-- Which stores are slow or get delivery orders wrong?
SELECT s.City + ' - ' + s.StoreName AS Store,
       COUNT(*) AS Deliveries,
       AVG(1.0 * f.DeliveryTimeMin) AS AvgMinutes,
       CAST(100.0 * AVG(CASE WHEN f.DeliveryTimeMin > 45 THEN 1.0 ELSE 0 END) AS DECIMAL(5,1)) AS PctOver45Min,
       CAST(100.0 * AVG(CASE WHEN f.OrderAccuracyFlag = 0 THEN 1.0 ELSE 0 END) AS DECIMAL(5,1)) AS PctWrongOrders
FROM dbo.FactSales f
JOIN dbo.DimStore s ON s.StoreID = f.StoreID
WHERE f.OrderType = 'Delivery'
GROUP BY s.City, s.StoreName
ORDER BY PctWrongOrders DESC;
