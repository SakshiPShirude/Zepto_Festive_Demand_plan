Blinkit Delivery SLA Diagnostic

Project Overview
This project analyses delivery performance using a simulated quick-commerce dataset inspired by Blinkit's business model.
The objective is to evaluate delivery SLA compliance, identify underperforming clusters and time bands, analyse category performance, and recommended operational improvements based on data.
The project follows a complete data analysis workflow, from data generation and SQL analysis to Excel dashboarding and business recommendations.

Business Problem
Quick-commerce businesses depend on fast and reliable deliveries. Delays can affect customer experience and operational efficiency.
the business needs to understand where delivery performance is falling below its target and which clusters, time bands, and product categories require attention.

Project Objectives
Measure overall delivery SLA compliance against the 80% target
Identify underperforming clusters and time bands
Analyse SLA performance across product categories
Evaluate daily performance trends
Provide data-driven recommendations for operational improvementS

Dataset Overview

Total orders: 6,000
Delivered orders: 5,616
Cancelled orders: 384
Dark stores: 13 (12 operational and 1 not yet live)
Observation period: 28 days (October 5 – November 1, 2026)
Dataset type: Simulated data created using Python

Tools & Technologies

SQL (SQLite): Data querying, filtering, joins, aggregation and segmentation.
Python: Dataset generation and CSV exports.
Microsoft Excel: Data analysis, PivotTables, charts, conditional formatting and dashboard creation.

KPI Definition

Primary KPI: Sub-10-Minute Delivery SLA Compliance

- SLA threshold: Delivery within 10 minutes (≤10 minutes)
- Target: At least 80%
- Denominator: Delivered orders only
- Cancelled orders are excluded from the calculation.

Formula:

SLA Compliance (%) = (Orders delivered within 10 minutes ÷ Total delivered orders) × 100

Key Findings

Overall SLA compliance: 79.01%, slightly below the 80% target.
Lowest-performing time band: Evening (69.17%).
Lowest-performing cluster: Whitefield (72.63%).
Weakest cluster–time-band segment: Whitefield Lunch (42.63%).
Andheri Evening: 48.49%.
Koramangala Evening: 59.54%.
Lowest reported category: Fruits & Vegetables (62.40%).
SLA compliance declined from 80.97% in the first 7 days to 76.14% in the last 7 days.

Business Recommendations

1. Prioritise Whitefield Lunch: Investigate order volume, preparation capacity and rider availability in the weakest-performing segment.
2. Review Evening Operations: Examine demand, staffing, rider availability and dispatch processes during evening hours.
3. Investigate Fruits & Vegetables: Review picking, handling, preparation and dispatch processes.
4. Monitor SLA Performance: Track compliance regularly against the 80% target.
5. Benchmark Stronger Segments: Compare better-performing clusters to identify potential improvement opportunities.

These are investigation recommendations based on simulated data. The underlying causes of delivery delays have not been established.

Project Workflow

1. Business problem definition and KPI design.
2. Simulated dataset creation using Python.
3. Data querying and analysis using SQL (SQLite).
4. Data aggregation and export using Python.
5. Excel analysis using PivotTables and charts.
6. Dashboard creation.
7. Business insights and recommendations.
8. Presentation and documentation.

Project Structure

Blinkit_Delivery_SLA_Diagnostic/
│
├── docs/
│   └── requirements.md
│
├── exports/
│   ├── daily_compliance.csv
│   ├── cluster_band_cells.csv
│   ├── category_compliance.csv
│   ├── kpi_summary.csv
│   ├── focus_delivery_minutes.csv
│   └── Blinkit_SLA_Analysis.xlsx
│
├── sql/
│   ├── 01_foundation.sql
│   ├── 02_aggregation_joins.sql
│   ├── 03_segments.sql
│   └── 04_trend.sql
│
├── scripts/
│   └── export_results.py
│
├── blinkit_sla.db
├── README.md
└── Blinkit_SLA_Diagnostic_Presentation.pptx

Limitations

The dataset is simulated and does not represent actual Blinkit operational data.
The analysis covers only 28 days of simulated activity.
The dataset does not contain sufficient operational details to establish the root causes of delivery delays.
Recommendations are investigation priorities, not confirmed solutions.
Findings should be validated against real operational data before making business decisions.


