SELECT
    ds.city,
    ds.cluster,
    hb.band,
    COUNT(*) AS delivered_orders,
    SUM(o.within_sla) AS orders_within_sla,
    ROUND(
        100.0 * SUM(o.within_sla) / COUNT(*), 2
    ) AS sla_compliance_percentage
FROM orders o
JOIN dark_stores ds
    ON o.store_id = ds.store_id
JOIN hour_bands hb
    ON strftime('%H', o.order_ts) = hb.hour_text
WHERE o.status = 'Delivered'
GROUP BY
    ds.city,
    ds.cluster,
    hb.band
HAVING COUNT(*) >= 150
ORDER BY sla_compliance_percentage ASC;
