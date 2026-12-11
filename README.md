# Retail-Data-Analytics-End-to-End-Analysis-Using-SQL-Python-Power-BI

## Project Overview

This project delivers an end-to-end analysis of retail transaction data, transforming raw ecommerce records into meaningful business insights using **SQL Server, Python (Pandas) and Power BI**.

The project covers data extraction, consolidation, data cleaning, exploratory data analysis, customer segmentation and interactive dashboard development. Particular attention is given to understanding customer purchasing behaviour through RFM (Recency, Frequency and Monetary) analysis and identifying potential customer churn.

The final output is an interactive Power BI dashboard designed to help businesses monitor sales performance, understand customer behaviour and identify opportunities to improve customer retention.

## Technologies Used

- **SQL Server:** Data extraction, joining datasets, data type standardisation, duplicate removal and data transformation.
- **Python:** Data cleaning, exploratory data analysis and customer segmentation.
- **Pandas & NumPy:** Data manipulation, feature engineering and analytical calculations.
- **Matplotlib & Seaborn:** Exploratory data visualisation.
- **Power BI:** Data modelling, DAX measures, KPI development and interactive dashboards.

## Project Workflow

### 1. SQL – Data Consolidation and Cleaning

The initial stage involved working with multiple retail transaction datasets covering different periods.

Key activities:

- Imported multiple annual retail datasets into SQL Server.
- Combined datasets using SQL queries and `UNION ALL` to create a consolidated retail transaction table.
- Standardised column structures and data types across datasets.
- Used `TRY_CONVERT()` to handle date and numeric conversions while preventing errors from invalid values.
- Applied `DECIMAL(10,2)` to standardise product prices.
- Used `ROW_NUMBER()` with `PARTITION BY` to identify and remove duplicate transactions.
- Used Common Table Expressions (CTEs) to organise and simplify transformation logic.
- Added a source identification column to maintain data lineage and track the original dataset.
- Created a cleaned output table for subsequent analysis.

**Key SQL concepts:**

`JOIN`, `UNION ALL`, `CTE`, `ROW_NUMBER()`, `PARTITION BY`, `TRY_CONVERT()`, `COALESCE()`, `CASE WHEN` and aggregate functions.

### 2. Python – Data Cleaning and Exploratory Data Analysis

After consolidating the datasets in SQL Server, the data was imported into Python for further cleaning and analysis using Pandas.

Key activities:

- Imported the consolidated dataset into Pandas DataFrames.
- Inspected dataset structure, data types and missing values.
- Identified and handled missing and invalid records.
- Removed duplicate transactions and performed additional data validation.
- Standardised date and numerical columns.
- Investigated negative quantities, unusual prices and potential outliers.
- Created additional analytical features to support customer-level analysis.
- Conducted exploratory data analysis to identify sales trends, purchasing patterns and customer behaviour.

**Libraries:** Pandas, NumPy, Matplotlib and Seaborn.

### 3. Customer Analytics – RFM Analysis and Churn Identification

A major component of the project involved understanding customer purchasing behaviour through RFM analysis.

RFM analysis evaluates customers across three dimensions:

| Metric | Description |
|---|---|
| Recency | How recently a customer made a purchase. |
| Frequency | How frequently a customer makes purchases. |
| Monetary | How much a customer spends over a given period. |

The three metrics were calculated at customer level to identify purchasing patterns and distinguish between different customer groups.

**Customer segmentation:**

- Identified recent and frequent purchasers.
- Analysed high-value customers based on monetary contribution.
- Distinguished between loyal, active and less-engaged customers.
- Examined customers with declining purchasing activity.

**Customer Churn Analysis**

Developed a custom rule-based churn identification approach using customer purchasing behaviour and recency.

The analysis helped identify customers who had not purchased within the defined inactivity period, allowing them to be classified as potentially churned or at risk of churn.

This provides a foundation for customer retention analysis and targeted marketing strategies.

### 4. Power BI – Interactive Dashboard Development

The final stage involved developing an interactive Power BI dashboard to present the analytical findings and translate data into actionable business insights.

**Dashboard components:**

- Overall sales performance and revenue trends.
- Total revenue and transaction KPIs.
- Unique customer and invoice counts.
- Product and stock performance analysis.
- Country-level sales distribution.
- Customer purchasing behaviour.
- RFM customer segmentation.
- Customer churn and retention analysis.

**Power BI techniques:**

- Data modelling and relationship management.
- DAX measures and calculated columns.
- Power Query transformations.
- Interactive slicers and filters.
- KPI cards and trend visualisations.
- Customer segmentation and performance reporting.

## Key Business Objectives

The project aims to answer important retail business questions:

1. How is overall retail sales performance changing over time?
2. Which products and countries contribute most to revenue?
3. Who are the most valuable customers?
4. How frequently do customers purchase?
5. Which customers are becoming inactive or potentially churned?
6. What opportunities exist to improve customer retention and revenue?


│
├── Power
