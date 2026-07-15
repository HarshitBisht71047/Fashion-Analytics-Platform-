-- Q16: Revenue and orders by channel (last touch)
SELECT 
    channel_source,
    COUNT(DISTINCT order_id)    AS total_orders,
    SUM(order_value_net)        AS total_revenue,
    ROUND(AVG(CAST(order_value_net AS FLOAT)), 2) AS aov
FROM FactOrders
WHERE delivery_status = 'Delivered'
GROUP BY channel_source
ORDER BY total_revenue DESC;


-- Q17: Meta ads ROAS by campaign
SELECT 
    c.campaign_name,
    c.creative_type,
    SUM(m.amount_spent)                 AS total_spend,
    SUM(m.purchase_conversion_value)    AS total_revenue,
    ROUND(
        SUM(m.purchase_conversion_value) /
        NULLIF(SUM(m.amount_spent), 0), 2
    )                                   AS roas,
    SUM(m.purchases)                    AS total_purchases,
    ROUND(AVG(m.cac), 2)               AS avg_cac
FROM FactMetaAds m
JOIN DimCampaign c ON m.campaign_id = c.campaign_id
GROUP BY c.campaign_name, c.creative_type
ORDER BY roas DESC;


-- Q18: Best performing creative type
SELECT 
    c.creative_type,
    SUM(m.amount_spent)                 AS total_spend,
    SUM(m.purchases)                    AS total_purchases,
    ROUND(
        SUM(m.purchase_conversion_value) /
        NULLIF(SUM(m.amount_spent), 0), 2
    )                                   AS roas,
    ROUND(AVG(m.cac), 2)               AS avg_cac,
    ROUND(AVG(m.hook_rate), 3)         AS avg_hook_rate
FROM FactMetaAds m
JOIN DimCampaign c ON m.campaign_id = c.campaign_id
GROUP BY c.creative_type
ORDER BY roas DESC;


-- Q19: Monthly Meta ad spend vs revenue
SELECT 
    d.year,
    d.month_name,
    SUM(m.amount_spent)                 AS ad_spend,
    SUM(m.purchase_conversion_value)    AS ad_revenue,
    ROUND(
        SUM(m.purchase_conversion_value) /
        NULLIF(SUM(m.amount_spent), 0), 2
    )                                   AS roas
FROM FactMetaAds m
JOIN DimDate d ON m.date_id = d.date_id
GROUP BY d.year, d.month, d.month_name
ORDER BY d.year, d.month;


-- Q20: CAC by adset type
SELECT 
    c.adset_name,
    SUM(m.amount_spent)     AS total_spend,
    SUM(m.purchases)        AS total_purchases,
    ROUND(AVG(m.cac), 2)   AS avg_cac,
    ROUND(AVG(m.roas), 2)  AS avg_roas
FROM FactMetaAds m
JOIN DimCampaign c ON m.campaign_id = c.campaign_id
GROUP BY c.adset_name
ORDER BY avg_cac ASC;