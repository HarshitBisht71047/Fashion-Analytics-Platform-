-- Q11: New vs repeat customer revenue split
SELECT 
    is_first_order,
    COUNT(DISTINCT order_id)    AS total_orders,
    SUM(order_value_net)        AS total_revenue,
    ROUND(AVG(CAST(order_value_net AS FLOAT)), 2) AS avg_order_value
FROM FactOrders
WHERE delivery_status = 'Delivered'
GROUP BY is_first_order;


-- Q12: Revenue by acquisition channel
SELECT 
    c.acquisition_channel,
    COUNT(DISTINCT o.order_id)  AS total_orders,
    SUM(o.order_value_net)      AS total_revenue,
    COUNT(DISTINCT o.customer_id) AS unique_customers,
    ROUND(AVG(CAST(o.order_value_net AS FLOAT)), 2) AS aov
FROM FactOrders o
JOIN DimCustomer c ON o.customer_id = c.customer_id
WHERE o.delivery_status = 'Delivered'
GROUP BY c.acquisition_channel
ORDER BY total_revenue DESC;


-- Q13: Revenue by city tier
SELECT 
    c.city_tier,
    COUNT(DISTINCT o.order_id)      AS total_orders,
    SUM(o.order_value_net)          AS total_revenue,
    COUNT(DISTINCT o.customer_id)   AS unique_customers
FROM FactOrders o
JOIN DimCustomer c ON o.customer_id = c.customer_id
WHERE o.delivery_status = 'Delivered'
GROUP BY c.city_tier
ORDER BY total_revenue DESC;


-- Q14: Customer retention rate by year
SELECT 
    d.year,
    COUNT(DISTINCT CASE WHEN o.is_first_order = 'First' 
          THEN o.customer_id END)   AS new_customers,
    COUNT(DISTINCT CASE WHEN o.is_first_order = 'Repeat' 
          THEN o.customer_id END)   AS repeat_customers,
    ROUND(
        COUNT(DISTINCT CASE WHEN o.is_first_order = 'Repeat' 
              THEN o.customer_id END) * 100.0 /
        NULLIF(COUNT(DISTINCT o.customer_id), 0), 2
    )                               AS retention_rate_pct
FROM FactOrders o
JOIN DimDate d ON o.date_id = d.date_id
GROUP BY d.year
ORDER BY d.year;


-- Q15: Top 10 customers by lifetime value
SELECT TOP 10
    o.customer_id,
    c.name,
    c.city,
    c.acquisition_channel,
    COUNT(DISTINCT o.order_id)  AS total_orders,
    SUM(o.order_value_net)      AS lifetime_value
FROM FactOrders o
JOIN DimCustomer c ON o.customer_id = c.customer_id
WHERE o.delivery_status = 'Delivered'
GROUP BY o.customer_id, c.name, c.city, c.acquisition_channel
ORDER BY lifetime_value DESC;