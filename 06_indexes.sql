-- Zepto SQL Index Performance

-- Create index on SKU ID
CREATE INDEX IF NOT EXISTS idx_weekly_sales_sku
ON weekly_sales(sku_id);

-- Create index on Week ID
CREATE INDEX IF NOT EXISTS idx_weekly_sales_week
ON weekly_sales(week_id);

-- Create index on SKU and Week together
CREATE INDEX IF NOT EXISTS idx_weekly_sales_sku_week
ON weekly_sales(sku_id, week_id);
-- Check query execution plan
EXPLAIN QUERY PLAN
SELECT *
FROM weekly_sales
WHERE sku_id = 19;
-- Check week_id index usage
EXPLAIN QUERY PLAN
SELECT *
FROM weekly_sales
WHERE week_id = 89;
-- Check combined index usage
EXPLAIN QUERY PLAN
SELECT *
FROM weekly_sales
WHERE sku_id = 19
AND week_id = 89;