import sqlite3
from pathlib import Path
from collections import defaultdict

# Connect to the project database
db_path = Path(__file__).with_name("zepto_festive.db")
conn = sqlite3.connect(db_path)
cursor = conn.cursor()

def get_count(table):
    cursor.execute(f"SELECT COUNT(*) FROM {table}")
    return cursor.fetchone()[0]

# 1. Verify database record counts
print("DATABASE VERIFICATION")

expected_counts = {
    "skus": 21,
    "calendar_weeks": 92,
    "weekly_sales": 1760,
    "committed_orders": 20
}

for table, expected in expected_counts.items():
    actual = get_count(table)
    print(f"{table}: {actual}")
    assert actual == expected, f"{table} count does not match!"

# 2. Read sales data using a JOIN
cursor.execute("""
    SELECT
        ws.sku_id,
        ws.units_sold,
        cw.season
    FROM weekly_sales ws
    JOIN calendar_weeks cw
        ON ws.week_id = cw.week_id
""")

sales_data = cursor.fetchall()

# 3. Calculate sales using Python dictionaries and loops
sku_weeks = defaultdict(int)
zero_sales = defaultdict(int)
total_sku_weeks = defaultdict(int)
category_sales = defaultdict(int)

for sku_id, units, season in sales_data:
    sku_weeks[sku_id] += 1
    total_sku_weeks[season] += 1
    category_sales[sku_id] += units

    if units == 0:
        zero_sales[season] += 1

# 4. Verify SKU sales weeks
print("\nSKU WEEK CHECK")

for sku_id in range(1, 22):
    expected = 88 if sku_id <= 20 else 0
    actual = sku_weeks[sku_id]
    print(f"SKU {sku_id}: {actual} weeks")
    assert actual == expected

# 5. Verify seasonal zero-sales records
print("\nSEASONAL ZERO-SALES CHECK")

for season in ["Festive", "Regular"]:
    print(
        season,
        "Total:", total_sku_weeks[season],
        "Zero sales:", zero_sales[season]
    )

assert total_sku_weeks["Festive"] == 80
assert zero_sales["Festive"] == 18

assert total_sku_weeks["Regular"] == 1680
assert zero_sales["Regular"] == 101

# 6. Verify category sales totals
print("\nCATEGORY SALES CHECK")

cursor.execute("""
    SELECT s.category, SUM(ws.units_sold)
    FROM skus s
    JOIN weekly_sales ws
        ON s.sku_id = ws.sku_id
    GROUP BY s.category
""")

for category, units in cursor.fetchall():
    print(f"{category}: {units}")

conn.close()

print("\nALL CHECKS PASSED!")
