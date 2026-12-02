import sqlite3
import csv
import os

conn = sqlite3.connect("blinkit_sla.db")
cursor = conn.cursor()

os.makedirs("exports", exist_ok=True)

queries = {
    "daily_compliance.csv": """
        SELECT order_date,
               COUNT(*) AS delivered_orders,
               SUM(within_sla) AS orders_within_sla,
               ROUND(100.0 * SUM(within_sla) / COUNT(*), 2)
                   AS sla_compliance_percentage
        FROM orders
        WHERE status = 'Delivered'
        GROUP BY order_date
        ORDER BY order_date;
    """,

    "cluster_band_cells.csv": """
        SELECT ds.city, ds.cluster, hb.band,
               COUNT(*) AS delivered_orders,
               SUM(o.within_sla) AS orders_within_sla,
               ROUND(100.0 * SUM(o.within_sla) / COUNT(*), 2)
                   AS sla_compliance_percentage
        FROM orders o
        JOIN dark_stores ds ON o.store_id = ds.store_id
        JOIN hour_bands hb
            ON strftime('%H', o.order_ts) = hb.hour_text
        WHERE o.status = 'Delivered'
        GROUP BY ds.city, ds.cluster, hb.band
        HAVING COUNT(*) >= 150
        ORDER BY sla_compliance_percentage ASC;
    """,

    "category_compliance.csv": """
        SELECT category,
               COUNT(*) AS delivered_orders,
               SUM(within_sla) AS orders_within_sla,
               ROUND(100.0 * SUM(within_sla) / COUNT(*), 2)
                   AS sla_compliance_percentage
        FROM orders
        WHERE status = 'Delivered'
        GROUP BY category
        ORDER BY sla_compliance_percentage ASC;
    """,

    "kpi_summary.csv": """
        SELECT COUNT(*) AS total_delivered_orders,
               SUM(within_sla) AS orders_within_sla,
               ROUND(100.0 * SUM(within_sla) / COUNT(*), 2)
                   AS sla_compliance_percentage
        FROM orders
        WHERE status = 'Delivered';
    """,

    "focus_delivery_minutes.csv": """
        SELECT ds.cluster, hb.band, o.delivery_minutes
        FROM orders o
        JOIN dark_stores ds ON o.store_id = ds.store_id
        JOIN hour_bands hb
            ON strftime('%H', o.order_ts) = hb.hour_text
        WHERE o.status = 'Delivered'
          AND (
              (ds.cluster = 'Andheri' AND hb.band = 'Evening')
              OR (ds.cluster = 'Whitefield' AND hb.band = 'Lunch')
              OR (ds.cluster = 'Thane' AND hb.band = 'Morning')
          );
    """
}

for filename, query in queries.items():
    cursor.execute(query)
    rows = cursor.fetchall()

    with open(os.path.join("exports", filename), "w", newline="") as file:
        writer = csv.writer(file)
        writer.writerow([column[0] for column in cursor.description])
        writer.writerows(rows)

    print(f"{filename} exported: {len(rows)} rows")

conn.close()
print("All exports completed successfully!")