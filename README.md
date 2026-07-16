# Sample-SuperStore-Business-Analytics
An end-to-end data analytics project using Python (Jupyter Notebook) for data cleaning, Google BigQuery for cloud SQL querying, and Looker Studio for interactive business intelligence dashboards to optimize retail profitability.

## 📌 Project Overview
An end-to-end data analytics project using Python (Jupyter Notebook) for data cleaning, Google BigQuery for cloud SQL querying, and Looker Studio for interactive business intelligence dashboards to optimize retail profitability. 

This project transforms raw, fragmented operational data into actionable, executive-level business insights. By engineering a scalable pipeline, I identified key profit leaks, regional trends, and high-value customer metrics to drive strategic growth.

---

## 🛠️ Tech Stack & Architecture
*   **Data Orchestration & Cleaning:** Jupyter Notebook (Python using Pandas & NumPy)
*   **Cloud Data Warehousing:** Google BigQuery (SQL Sandbox)
*   **Business Intelligence & Visualization:** Looker Studio

---

## 🚀 Data Pipeline Workflow

### 1. Data Cleaning & Preprocessing (Jupyter Notebook)
*   Imported the raw dataset into an interactive Python environment.
*   Conducted exploratory data analysis (EDA) to verify data integrity, handle data types, and check for missing/null values.
*   Standardized text fields and calculated core baseline constants to ensure precise downstream calculations.
*   *The complete step-by-step data preparation script can be found in the repository as `Superstore_Datapreprocessing.ipynb`.*

### 2. Cloud-Based Analytical Querying (Google BigQuery)
*   Migrated the polished dataset into a Google Cloud BigQuery table environment.
*   Executed complex SQL queries to calculate business-critical metrics including regional sales aggregates, profit margins across distinct product categories, and transaction distribution frequencies.
*   *You can view the production queries directly inside the repository file `business_metrics_analysis.sql` or via my standalone [GitHub Gist Link](https://gist.github.com/ethicalinsight/cf8afa5701b63ce31aa493194c8f6220).*

### 3. Interactive Data Storytelling (Looker Studio)
*   Connected the BigQuery dataset directly to Looker Studio.
*   Designed an interactive executive dashboard visualizing total sales volumes, dynamic profit margins, top-performing product sub-categories, and performance matrices mapping region-specific performance.
*   🎨 **[View the Live Interactive Looker Studio Dashboard Here](https://datastudio.google.com/reporting/3c8aa67b-c078-4f79-9fa1-ddbf173d400e)**

---

## 📊 Key Business Insights Revealed
*   **Category Performance:** While Technology products drive the highest revenue streams, deep discounting strategies in specific Furniture lines (e.g., Tables) cause major regional profit drains.
*   **Regional Variance:** The Western region consistently outperforms other markets in volume and profitability, highlighting optimization opportunities for Central and Southern logistics.
*   **Shipping Optimization:** Standard Class shipping represents the massive majority of customer orders, presenting a clear path to bundle orders and negotiate stronger carrier rates to improve net margins.
