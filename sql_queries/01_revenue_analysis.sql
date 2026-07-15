-- Q1: Total revenue, orders and AOV by year
SELECT 
    d.year,
    COUNT(DISTINCT o.order_id)          AS total_orders,
    SUM(o.order_value_net)              AS total_revenue,
    ROUND(AVG(CAST(o.order_value_net AS FLOAT)), 2) AS avg_order_value
FROM FactOrders o
JOIN DimDate d ON o.date_id = d.date_id
WHERE o.delivery_status = 'Delivered'
GROUP BY d.year
ORDER BY d.year;


-- Q2: Monthly revenue trend
SELECT 
    d.year,
    d.month,
    d.month_name,
    SUM(o.order_value_net)              AS monthly_revenue,
    COUNT(DISTINCT o.order_id)          AS monthly_orders
FROM FactOrders o
JOIN DimDate d ON o.date_id = d.date_id
WHERE o.delivery_status = 'Delivered'
GROUP BY d.year, d.month, d.month_name
ORDER BY d.year, d.month;


-- Q3: Revenue by day of week (which day sells most)
SELECT 
    DATENAME(WEEKDAY, d.full_date)      AS day_of_week,
    COUNT(DISTINCT o.order_id)          AS total_orders,
    SUM(o.order_value_net)              AS total_revenue
FROM FactOrders o
JOIN DimDate d ON o.date_id = d.date_id
WHERE o.delivery_status = 'Delivered'
GROUP BY DATENAME(WEEKDAY, d.full_date)
ORDER BY total_revenue DESC;


-- Q4: Revenue by quarter
SELECT 
    d.year,
    d.quarter,
    SUM(o.order_value_net)              AS quarterly_revenue,
    COUNT(DISTINCT o.order_id)          AS quarterly_orders
FROM FactOrders o
JOIN DimDate d ON o.date_id = d.date_id
WHERE o.delivery_status = 'Delivered'
GROUP BY d.year, d.quarter
ORDER BY d.year, d.quarter;


-- Q5: Month over month revenue growth
WITH monthly_revenue AS (
    SELECT 
        d.year,
        d.month,
        SUM(o.order_value_net) AS revenue
    FROM FactOrders o
    JOIN DimDate d ON o.date_id = d.date_id
    WHERE o.delivery_status = 'Delivered'
    GROUP BY d.year, d.month
)
SELECT 
    year,
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY year, month) AS prev_month_revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY year, month)) * 100.0 /
        NULLIF(LAG(revenue) OVER (ORDER BY year, month), 0), 2
    ) AS mom_growth_pct
FROM monthly_revenue
ORDER BY year, month;