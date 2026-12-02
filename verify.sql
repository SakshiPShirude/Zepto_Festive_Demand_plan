-- Zepto database verification

-- 1. Count SKUs
SELECT COUNT(*) AS total_skus FROM skus;

-- 2. Count calendar weeks
SELECT COUNT(*) AS total_weeks FROM calendar_weeks;

-- 3. Count weekly sales records
SELECT COUNT(*) AS total_sales_rows FROM weekly_sales;

-- 4. Count committed orders
SELECT COUNT(*) AS total_committed_orders FROM committed_orders;

-- 5. Count weeks by season
SELECT season, COUNT(*) AS total_weeks
FROM calendar_weeks
GROUP BY season;
-- Database Verification Results
-- SKUs: 21
-- Calendar Weeks: 92
-- Weekly Sales: 1760
-- Committed Orders: 20
-- Festive Weeks: 8
-- Regular Weeks: 84