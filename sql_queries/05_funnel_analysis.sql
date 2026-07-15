-- Q21: Overall website funnel
SELECT 
    SUM(sessions)           AS total_sessions,
    SUM(product_views)      AS total_product_views,
    SUM(add_to_cart)        AS total_add_to_cart,
    SUM(begin_checkout)     AS total_checkout,
    SUM(purchased)          AS total_purchases,
    ROUND(SUM(product_views) * 100.0 / NULLIF(SUM(sessions), 0), 2)
                            AS session_to_view_pct,
    ROUND(SUM(add_to_cart) * 100.0 / NULLIF(SUM(product_views), 0), 2)
                            AS view_to_cart_pct,
    ROUND(SUM(begin_checkout) * 100.0 / NULLIF(SUM(add_to_cart), 0), 2)
                            AS cart_to_checkout_pct,
    ROUND(SUM(purchased) * 100.0 / NULLIF(SUM(begin_checkout), 0), 2)
                            AS checkout_to_purchase_pct
FROM FactWebsiteSessions;


-- Q22: Funnel by traffic source
SELECT 
    traffic_source,
    SUM(sessions)           AS total_sessions,
    SUM(product_views)      AS total_views,
    SUM(add_to_cart)        AS total_cart,
    SUM(begin_checkout)     AS total_checkout,
    SUM(purchased)          AS total_purchases,
    ROUND(SUM(purchased) * 100.0 / 
          NULLIF(SUM(sessions), 0), 2) AS overall_cvr
FROM FactWebsiteSessions
GROUP BY traffic_source
ORDER BY overall_cvr DESC;


-- Q23: Funnel by device
SELECT 
    device_category,
    SUM(sessions)           AS total_sessions,
    SUM(purchased)          AS total_purchases,
    ROUND(SUM(purchased) * 100.0 / 
          NULLIF(SUM(sessions), 0), 2) AS conversion_rate,
    ROUND(AVG(CAST(revenue AS FLOAT)), 2) AS avg_revenue_per_session
FROM FactWebsiteSessions
GROUP BY device_category
ORDER BY conversion_rate DESC;


-- Q24: Top converting cities
SELECT TOP 10
    city,
    SUM(sessions)           AS total_sessions,
    SUM(purchased)          AS total_purchases,
    ROUND(SUM(purchased) * 100.0 / 
          NULLIF(SUM(sessions), 0), 2) AS conversion_rate,
    SUM(revenue)            AS total_revenue
FROM FactWebsiteSessions
GROUP BY city
ORDER BY conversion_rate DESC;


-- Q25: Funnel drop off by month
SELECT 
    d.year,
    d.month_name,
    SUM(s.sessions)         AS sessions,
    SUM(s.add_to_cart)      AS cart,
    SUM(s.begin_checkout)   AS checkout,
    SUM(s.purchased)        AS purchases,
    ROUND(SUM(s.purchased) * 100.0 /
          NULLIF(SUM(s.sessions), 0), 2) AS monthly_cvr
FROM FactWebsiteSessions s
JOIN DimDate d ON s.date_id = d.date_id
GROUP BY d.year, d.month, d.month_name
ORDER BY d.year, d.month;