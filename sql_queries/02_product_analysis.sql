-- Q6: Top 10 products by revenue
SELECT TOP 10
    p.sku_id,
    p.category,
    p.vendor,
    COUNT(DISTINCT o.order_id)  AS total_orders,
    SUM(o.selling_price)        AS total_revenue,
    ROUND(AVG(CAST(o.selling_price AS FLOAT)), 2) AS avg_selling_price
FROM FactOrders o
JOIN DimProduct p ON o.sku_id = p.sku_id
WHERE o.delivery_status = 'Delivered'
GROUP BY p.sku_id, p.category, p.vendor
ORDER BY total_revenue DESC;


-- Q7: Revenue and return rate by category
SELECT 
    p.category,
    COUNT(DISTINCT o.order_id)      AS total_orders,
    SUM(o.selling_price)            AS total_revenue,
    SUM(CASE WHEN o.is_returned = 'Y' THEN 1 ELSE 0 END) AS total_returns,
    ROUND(
        SUM(CASE WHEN o.is_returned = 'Y' THEN 1.0 ELSE 0 END) /
        COUNT(*) * 100, 2
    )                               AS return_rate_pct
FROM FactOrders o
JOIN DimProduct p ON o.sku_id = p.sku_id
GROUP BY p.category
ORDER BY total_revenue DESC;


-- Q8: Worst performing products (low revenue + high returns)
SELECT 
    p.sku_id,
    p.category,
    SUM(o.selling_price)        AS total_revenue,
    ROUND(
        SUM(CASE WHEN o.is_returned = 'Y' THEN 1.0 ELSE 0 END) /
        COUNT(*) * 100, 2
    )                           AS return_rate_pct
FROM FactOrders o
JOIN DimProduct p ON o.sku_id = p.sku_id
GROUP BY p.sku_id, p.category
ORDER BY total_revenue ASC, return_rate_pct DESC;


-- Q9: Top return reasons
SELECT 
    return_reason,
    COUNT(*)                    AS total_returns,
    ROUND(COUNT(*) * 100.0 / 
        SUM(COUNT(*)) OVER(), 2) AS pct_of_returns
FROM FactOrders
WHERE is_returned = 'Y'
    AND return_reason IS NOT NULL
GROUP BY return_reason
ORDER BY total_returns DESC;


-- Q10: Category revenue trend by year
SELECT 
    d.year,
    p.category,
    SUM(o.selling_price)        AS revenue
FROM FactOrders o
JOIN DimProduct p ON o.sku_id = p.sku_id
JOIN DimDate d    ON o.date_id = d.date_id
WHERE o.delivery_status = 'Delivered'
GROUP BY d.year, p.category
ORDER BY d.year, revenue DESC;