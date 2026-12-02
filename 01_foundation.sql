SELECT*
FROM orders
LIMIT 10;
SELECT COUNT(*) AS total_orders
FROM orders;
SELECT
    status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY status;
SELECT
    COUNT(*) AS total_delivered_orders,
    SUM(within_sla) AS orders_within_sla,
    ROUND(
        100.0 * SUM(within_sla) / COUNT(*), 2
    ) AS sla_compliance_percentage
FROM orders
WHERE status = 'Delivered';