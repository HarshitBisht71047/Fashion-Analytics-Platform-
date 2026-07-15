-- Q26: Vendor delivery performance
SELECT 
    p.vendor,
    COUNT(*)                AS total_orders,
    ROUND(AVG(CAST(po.lead_time AS FLOAT)), 1) AS avg_lead_days,
    SUM(CASE WHEN po.[Actual delivery] > po.[Expected delivery] 
        THEN 1 ELSE 0 END) AS late_deliveries,
    ROUND(
        SUM(CASE WHEN po.[Actual delivery] > po.[Expected delivery]
            THEN 1.0 ELSE 0 END) / COUNT(*) * 100, 2
    )                       AS late_delivery_pct
FROM FactOrders o
JOIN DimProduct p   ON o.sku_id = p.sku_id
JOIN (SELECT SKU, [Actual delivery], 
             [Expected delivery], Lead_time as lead_time
      FROM cleaned_purchase_orders) po ON p.sku_id = po.SKU
GROUP BY p.vendor
ORDER BY late_delivery_pct DESC;


-- Q27: Dead stock analysis
SELECT 
    SKU,
    Category,
    Size,
    [Units in stock],
    [Days of inventory left],
    [Dead stock flag]
FROM cleaned_inventory_snapshots
WHERE [Dead stock flag] = 'Y'
ORDER BY [Days of inventory left] DESC;


-- Q28: Payment mode analysis
SELECT 
    payment_mode,
    COUNT(DISTINCT order_id)    AS total_orders,
    SUM(order_value_net)        AS total_revenue,
    ROUND(
        SUM(CASE WHEN delivery_status = 'RTO' 
            THEN 1.0 ELSE 0 END) /
        COUNT(*) * 100, 2
    )                           AS rto_rate_pct
FROM FactOrders
GROUP BY payment_mode
ORDER BY total_orders DESC;


-- Q29: RTO rate by channel
SELECT 
    channel_source,
    COUNT(DISTINCT order_id)    AS total_orders,
    SUM(CASE WHEN delivery_status = 'RTO' 
        THEN 1 ELSE 0 END)      AS rto_orders,
    ROUND(
        SUM(CASE WHEN delivery_status = 'RTO' 
            THEN 1.0 ELSE 0 END) /
        COUNT(*) * 100, 2
    )                           AS rto_rate_pct
FROM FactOrders
GROUP BY channel_source
ORDER BY rto_rate_pct DESC;


-- Q30: Overall order health summary
SELECT 
    delivery_status,
    COUNT(DISTINCT order_id)    AS total_orders,
    SUM(order_value_gross)      AS gross_revenue,
    ROUND(
        COUNT(DISTINCT order_id) * 100.0 /
        SUM(COUNT(DISTINCT order_id)) OVER(), 2
    )                           AS pct_of_orders
FROM FactOrders
GROUP BY delivery_status
ORDER BY total_orders DESC;