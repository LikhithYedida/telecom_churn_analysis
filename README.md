📊 Telecom Customer Churn Analysis — SQL + Power BI End-to-End Project

This project analyzes the key drivers behind customer churn for a telecom company using PostgreSQL, SQL, feature engineering, and an interactive Power BI dashboard.
The goal is to identify high-risk customer segments and provide actionable insights to reduce churn and increase retention.

📁 Project Structure
customer_churn_project/
│
├── data/
│   └── telecom_churn_clean.csv
│
├── sql/
│   └── churn_analysis.sql
│
├── images/
│   ├── powerbi/
│   │   ├── full_dashboard.png
│   │   ├── contract_chart.png
│   │   ├── price_tier_chart.png
│   │   └── tenure_chart.png
│   │
│   └── sql/
│       ├── contract_query.png
│       ├── tenure_query.png
│       ├── price_tier_query.png
│       └── segmentation_filter.png
│
├── powerbi/
│   └── telecom_churn_dashboard.pbix
│
└── README.md

🛠 Technologies Used
Component	Tools
Database	PostgreSQL 17
Querying	SQL (CTEs, Aggregations, CASE statements)
BI & Visualization	Power BI, DAX
Version Control	Git, GitHub
Data Cleaning	SQL-based transformations
🧹 1. Data Cleaning & Preparation (SQL)
✔ Converted blank strings in TotalCharges to NULL
✔ Casted TotalCharges from text → numeric
✔ Created engineered features:
Tenure Groups

0–1 year

1–2 years

2–4 years

4+ years

Monthly Charges Segments

Low

Medium

High

A complete SQL script is included here:
📄 sql/churn_analysis.sql

🔍 2. Exploratory Data Analysis (SQL)

Key analyses performed:

Churn Rate by Contract Type
Contract Type	Churn Rate
Month-to-month	42.71%
One-year	11.27%
Two-year	2.83%

➡️ Customers paying month-to-month are 15× more likely to churn.

Churn Rate by Tenure Group
Tenure Group	Churn Rate
0–1 year	47.44%
1–2 years	28.71%
2–4 years	20.39%
4+ years	9.51%

➡️ New customers churn the most → weak onboarding experience.

Churn Rate by Price Tier
Price Tier	Churn Rate
High	33.99%
Medium	29.50%
Low	11.59%

➡️ High-charge customers churn 3× more.

Other Dimensions

Billing method

Internet type

Tech support

Online security

Gender

Partner/dependent status

These are included in the SQL script.

📊 3. Power BI Dashboard

The interactive dashboard contains:

✔ KPI Cards

Total Customers

Churn Rate %

✔ Core Visuals

Churn Rate by Contract

Churn Rate by Tenure Group

Churn Rate by Price Tier

Custom High-Risk Segmentation Filter

Dashboard file:
📁 powerbi/telecom_churn_dashboard.pbix

Screenshots:
📁 images/powerbi/

🔥 4. High-Risk Customer Segment Identified

The most churn-prone customers have:

Contract: Month-to-month

Tenure: 0–1 year

Monthly Charges: High

Internet: Fiber

Payment Method: Electronic Check

🧠 This segment has ~60% churn probability.

💡 5. Recommendations to Reduce Churn
1️⃣ Convert short-term customers to long-term contracts

Offer discounts for 1-year and 2-year plans.

2️⃣ Improve onboarding for new customers

Most churn occurs within the first 12 months.

3️⃣ Provide incentives for high-charge customers

Loyalty benefits, free add-ons, usage-based billing.

4️⃣ Optimize billing experience

Electronic check users churn the most → transition them to automated billing.

5️⃣ Expand technical support and security bundles

Customers using support services churn significantly less.

🚀 6. How to Run This Project
Step 1 — Import Data

Load telecom_churn_raw.csv into PostgreSQL.

Step 2 — Run SQL Script

Execute sql/churn_analysis.sql in pgAdmin.

Step 3 — Export the Clean Data

Export telecom_churn_clean table → save as data/telecom_churn_clean.csv.

Step 4 — Load into Power BI

Use the clean dataset to build visuals.

📬 Contact

If you’d like to discuss analytics, churn modeling, or BI design — feel free to connect!

Author : Likhith Yedida
