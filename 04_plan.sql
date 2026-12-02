-- Zepto Festive Stocking Plan

WITH sku_season_sales AS (
    SELECT
        s.sku_id,
        s.category,
        AVG(CASE
            WHEN ws.week_no BETWEEN 25 AND 36
            THEN ws.units_sold
        END) AS pre_festive_avg,
        AVG(CASE
            WHEN ws.week_no BETWEEN 37 AND 40
            THEN ws.units_sold
        END) AS festive_avg
    FROM skus s
    JOIN weekly_sales ws
        ON s.sku_id = ws.sku_id
    GROUP BY s.sku_id, s.category
),

sku_uplifts AS (
    SELECT
        sku_id,
        category,
        festive_avg / NULLIF(pre_festive_avg, 0) AS sku_uplift
    FROM sku_season_sales
),

category_uplifts AS (
    SELECT
        category,
        AVG(sku_uplift) AS category_uplift
    FROM sku_uplifts
    GROUP BY category
),

baseline AS (
    SELECT
        sku_id,
        COUNT(*) AS clean_weeks,
        AVG(units_sold) AS baseline_units
    FROM weekly_sales
    WHERE week_no BETWEEN 77 AND 88
    GROUP BY sku_id
)

SELECT
    s.sku_id,
    s.sku_name,
    s.category,
    COALESCE(b.clean_weeks, 0) AS clean_weeks,
    ROUND(COALESCE(b.baseline_units, 0), 2) AS baseline_units,
    ROUND(cu.category_uplift, 4) AS category_uplift,
    ROUND(
        COALESCE(b.baseline_units, 0) * cu.category_uplift,
        0
    ) AS planned_weekly_units,
    COALESCE(co.committed_weekly_units, 0)
        AS committed_weekly_units
FROM skus s
LEFT JOIN baseline b
    ON s.sku_id = b.sku_id
LEFT JOIN category_uplifts cu
    ON s.category = cu.category
LEFT JOIN committed_orders co
    ON s.sku_id = co.sku_id
ORDER BY s.sku_id;
-- 33. Identify SKUs where committed units exceed planned units
WITH plan AS (
    SELECT
        s.sku_id,
        s.sku_name,
        ROUND(
            AVG(CASE
                WHEN ws.week_no BETWEEN 77 AND 88
                THEN ws.units_sold
            END) * cu.category_uplift,
            0
        ) AS planned_weekly_units
    FROM skus s
    JOIN weekly_sales ws
        ON s.sku_id = ws.sku_id
    JOIN (
        SELECT
            category,
            AVG(sku_uplift) AS category_uplift
        FROM (
            SELECT
                s.category,
                AVG(CASE
                    WHEN cw.season = 'Festive'
                    THEN ws.units_sold
                END) /
                NULLIF(AVG(CASE
                    WHEN cw.season = 'Regular'
                    THEN ws.units_sold
                END), 0) AS sku_uplift
            FROM skus s
            JOIN weekly_sales ws ON s.sku_id = ws.sku_id
            JOIN calendar_weeks cw ON ws.week_id = cw.week_id
            GROUP BY s.sku_id, s.category
        )
        GROUP BY category
    ) cu ON s.category = cu.category
    GROUP BY s.sku_id, s.sku_name, cu.category_uplift
)
SELECT
    p.sku_id,
    p.sku_name,
    p.planned_weekly_units,
    co.committed_weekly_units,
    co.committed_weekly_units - p.planned_weekly_units AS difference
FROM plan p
JOIN committed_orders co ON p.sku_id = co.sku_id
WHERE co.committed_weekly_units > p.planned_weekly_units
ORDER BY difference DESC;