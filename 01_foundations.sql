-- 1. WHERE: Find Pooja & Decor SKUs

SELECT *
FROM skus
WHERE category = 'Pooja & Decor';
-- 2. DISTINCT: Display unique categories
SELECT DISTINCT category
FROM skus;
-- 3. ORDER BY and LIMIT: Top 3 expensive SKUs
SELECT sku_id, sku_name, unit_price_inr
FROM skus
ORDER BY unit_price_inr DESC
LIMIT 3;
-- 4. IN: Find products from selected categories
SELECT sku_id, sku_name, category
FROM skus
WHERE category IN ('Sweets & Mithai', 'Pooja & Decor');
-- 5. BETWEEN: Find SKUs priced between ₹100 and ₹300
SELECT sku_id, sku_name, unit_price_inr
FROM skus
WHERE unit_price_inr BETWEEN 100 AND 300;
-- 6. LIKE: Find SKUs containing the word Box
SELECT sku_id, sku_name
FROM skus
WHERE sku_name LIKE '%Box%';
-- 7. IS NULL: Find SKUs with missing lead time
SELECT sku_id, sku_name, lead_time_days
FROM skus
WHERE lead_time_days IS NULL;
-- 8. Calculated column: Calculate 18% tax
SELECT
    sku_name,
    unit_price_inr,
    ROUND(unit_price_inr * 0.18, 2) AS tax_amount
FROM skus;
-- 9. COUNT: Count SKUs in each category
SELECT
    category,
    COUNT(*) AS total_skus
FROM skus
GROUP BY category;
-- 10. SUM: Total sales by category
SELECT
    s.category,
    SUM(ws.units_sold) AS total_units_sold
FROM skus s
JOIN weekly_sales ws
    ON s.sku_id = ws.sku_id
GROUP BY s.category
ORDER BY total_units_sold DESC;
-- 11. AVG: Average weekly sales by category
SELECT
    s.category,
    ROUND(AVG(ws.units_sold), 2) AS avg_weekly_sales
FROM skus s
JOIN weekly_sales ws
    ON s.sku_id = ws.sku_id
GROUP BY s.category
ORDER BY avg_weekly_sales DESC;
-- 12. HAVING: Categories with sales above 300000
SELECT
    s.category,
    SUM(ws.units_sold) AS total_units_sold
FROM skus s
JOIN weekly_sales ws
    ON s.sku_id = ws.sku_id
GROUP BY s.category
HAVING SUM(ws.units_sold) > 300000;
-- 13. LEFT JOIN: Count sales weeks for every SKU
SELECT
    s.sku_id,
    s.sku_name,
    COUNT(ws.week_id) AS sku_weeks
FROM skus s
LEFT JOIN weekly_sales ws
    ON s.sku_id = ws.sku_id
GROUP BY s.sku_id, s.sku_name
ORDER BY sku_weeks ASC;
-- 14. CASE WHEN: Classify sales by season
SELECT
    week_id,
    week_number,
    CASE
        WHEN season = 'Festive' THEN 'Festive Season'
        ELSE 'Regular Season'
    END AS season_type
FROM calendar_weeks;
-- 15. Compare festive and regular season sales
SELECT
    cw.season,
    SUM(ws.units_sold) AS total_units_sold
FROM calendar_weeks cw
JOIN weekly_sales ws
    ON cw.week_id = ws.week_id
GROUP BY cw.season;
-- 16. Count zero-sales SKU-weeks by season
SELECT
    cw.season,
    COUNT(*) AS total_sku_weeks,
    SUM(CASE
        WHEN ws.units_sold = 0 THEN 1
        ELSE 0
    END) AS zero_sales_weeks
FROM calendar_weeks cw
JOIN weekly_sales ws
    ON cw.week_id = ws.week_id
GROUP BY cw.season;
-- 17. ROW_NUMBER: Rank SKUs within each category
WITH sku_sales AS (
    SELECT
        s.sku_id,
        s.sku_name,
        s.category,
        SUM(ws.units_sold) AS total_units_sold
    FROM skus s
    JOIN weekly_sales ws
        ON s.sku_id = ws.sku_id
    GROUP BY s.sku_id, s.sku_name, s.category
)
SELECT
    sku_id,
    sku_name,
    category,
    total_units_sold,
    ROW_NUMBER() OVER (
        PARTITION BY category
        ORDER BY total_units_sold DESC
    ) AS category_rank
FROM sku_sales;
-- 18. RANK: Rank SKUs within each category
WITH sku_sales AS (
    SELECT
        s.sku_id,
        s.sku_name,
        s.category,
        SUM(ws.units_sold) AS total_units_sold
    FROM skus s
    JOIN weekly_sales ws
        ON s.sku_id = ws.sku_id
    GROUP BY s.sku_id, s.sku_name, s.category
)
SELECT
    sku_id,
    sku_name,
    category,
    total_units_sold,
    RANK() OVER (
        PARTITION BY category
        ORDER BY total_units_sold DESC
    ) AS category_rank
FROM sku_sales;
-- 19. LAG: Compare current and previous week's sales
SELECT
    sku_id,
    week_id,
    units_sold,
    LAG(units_sold) OVER (
        PARTITION BY sku_id
        ORDER BY week_id
    ) AS previous_week_sales
FROM weekly_sales;
-- 20. LEAD: Compare current and next week's sales
SELECT
    sku_id,
    week_id,
    units_sold,
    LEAD(units_sold) OVER (
        PARTITION BY sku_id
        ORDER BY week_id
    ) AS next_week_sales
FROM weekly_sales;
-- 21. Running total of sales for each SKU
SELECT
    sku_id,
    week_id,
    units_sold,
    SUM(units_sold) OVER (
        PARTITION BY sku_id
        ORDER BY week_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total
FROM weekly_sales;
-- 22. Subquery: SKUs above average total sales
SELECT
    s.sku_id,
    s.sku_name,
    SUM(ws.units_sold) AS total_units_sold
FROM skus s
JOIN weekly_sales ws
    ON s.sku_id = ws.sku_id
GROUP BY s.sku_id, s.sku_name
HAVING SUM(ws.units_sold) > (
    SELECT AVG(sku_total)
    FROM (
        SELECT SUM(units_sold) AS sku_total
        FROM weekly_sales
        GROUP BY sku_id
    )
)
ORDER BY total_units_sold DESC;
-- 23. Highest-selling SKU
SELECT
    s.sku_id,
    s.sku_name,
    SUM(ws.units_sold) AS total_units_sold
FROM skus s
JOIN weekly_sales ws ON s.sku_id = ws.sku_id
GROUP BY s.sku_id, s.sku_name
ORDER BY total_units_sold DESC
LIMIT 1;
-- 24. Lowest-selling SKU
SELECT
    s.sku_id,
    s.sku_name,
    SUM(ws.units_sold) AS total_units_sold
FROM skus s
JOIN weekly_sales ws ON s.sku_id = ws.sku_id
GROUP BY s.sku_id, s.sku_name
ORDER BY total_units_sold ASC
LIMIT 1;
-- 25. Count weeks by season
SELECT
    season,
    COUNT(*) AS total_weeks
FROM calendar_weeks
GROUP BY season;
-- 26. Average sales by season
SELECT
    cw.season,
    ROUND(AVG(ws.units_sold), 2) AS avg_units_sold
FROM calendar_weeks cw
JOIN weekly_sales ws ON cw.week_id = ws.week_id
GROUP BY cw.season;
-- 27. SKUs with missing lead time
SELECT
    sku_id,
    sku_name,
    category,
    lead_time_days
FROM skus
WHERE lead_time_days IS NULL;
-- 28. Committed orders by category
SELECT
    s.category,
    COUNT(*) AS committed_order_count,
    SUM(co.committed_units) AS total_committed_units
FROM committed_orders co
JOIN skus s ON co.sku_id = s.sku_id
GROUP BY s.category
ORDER BY total_committed_units DESC;
-- 29. Category-wise seasonal sales
SELECT
    s.category,
    cw.season,
    SUM(ws.units_sold) AS total_units_sold
FROM weekly_sales ws
JOIN skus s ON ws.sku_id = s.sku_id
JOIN calendar_weeks cw ON ws.week_id = cw.week_id
GROUP BY s.category, cw.season
ORDER BY s.category, cw.season;
-- 30. Zero festive sales by SKU
SELECT
    s.sku_id,
    s.sku_name,
    COUNT(*) AS festive_weeks,
    SUM(CASE
        WHEN ws.units_sold = 0 THEN 1
        ELSE 0
    END) AS zero_sales_weeks
FROM skus s
JOIN weekly_sales ws ON s.sku_id = ws.sku_id
JOIN calendar_weeks cw ON ws.week_id = cw.week_id
WHERE cw.season = 'Festive'
GROUP BY s.sku_id, s.sku_name
ORDER BY zero_sales_weeks DESC;
-- 31. Calculate festive demand uplift by category
WITH seasonal_sales AS (
    SELECT
        s.category,
        cw.season,
        AVG(ws.units_sold) AS avg_weekly_sales
    FROM skus s
    JOIN weekly_sales ws
        ON s.sku_id = ws.sku_id
    JOIN calendar_weeks cw
        ON ws.week_id = cw.week_id
    GROUP BY s.category, cw.season
)
SELECT
    category,
    ROUND(
        MAX(CASE WHEN season = 'Festive'
            THEN avg_weekly_sales END) /
        MAX(CASE WHEN season = 'Regular'
            THEN avg_weekly_sales END),
        4
    ) AS festive_uplift
FROM seasonal_sales
GROUP BY category;