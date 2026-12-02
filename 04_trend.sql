SELECT
    order_date,
    COUNT(*) AS delivered_orders,
    SUM(within_sla) AS orders_within_sla,
    ROUND(
        100.0 * SUM(within_sla) / COUNT(*), 2
    ) AS sla_compliance_percentage
FROM orders
WHERE status = 'Delivered'
GROUP BY order_date
ORDER BY order_date;