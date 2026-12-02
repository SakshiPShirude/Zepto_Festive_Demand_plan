-- Zepto Holdback Validation

WITH baseline AS (
    SELECT
        sku_id,
        AVG(units_sold) AS baseline_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 73 AND 84
      AND stockout_days = 0
    GROUP BY sku_id
),

actual AS (
    SELECT
        sku_id,
        AVG(units_sold) AS actual_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 85 AND 88
    GROUP BY sku_id
),

sku_gap AS (
    SELECT
        s.category,
        b.sku_id,
        b.baseline_avg,
        a.actual_avg,
        (a.actual_avg - b.baseline_avg) * 100.0
            / NULLIF(b.baseline_avg, 0) AS gap_pct
    FROM baseline b
    JOIN actual a ON b.sku_id = a.sku_id
    JOIN skus s ON b.sku_id = s.sku_id
)

SELECT
    category,
    COUNT(*) AS sku_count,
    ROUND(AVG(gap_pct), 2) AS avg_gap_pct
FROM sku_gap
GROUP BY category
ORDER BY category;