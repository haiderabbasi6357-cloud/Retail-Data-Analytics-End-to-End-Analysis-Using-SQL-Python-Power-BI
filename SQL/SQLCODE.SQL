
/*
=========================================================
PROJECT: RETAIL DATA ANALYTICS
FILE: Retail_Data_Cleaning.sql
DATABASE: EcommerceCustomerAnalytics
TOOL: Microsoft SQL Server

PURPOSE:
1. Consolidate annual retail datasets.
2. Standardise data types.
3. Check missing values.
4. Identify duplicate transactions.
5. Remove duplicate records.
6. Validate the final cleaned dataset.
=========================================================
*/


/* =====================================================
   STEP 1: DATA CONSOLIDATION
   Combine annual datasets using UNION ALL
===================================================== */

-- Remove existing table when rerunning the script
IF OBJECT_ID('EcommerceCustomerAnalytics.dbo.RetailCombine', 'U') IS NOT NULL
    DROP TABLE EcommerceCustomerAnalytics.dbo.RetailCombine;


SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,

    COALESCE(
        TRY_CONVERT(DATETIME2, InvoiceDate, 120),
        TRY_CONVERT(DATETIME2, InvoiceDate, 105)
    ) AS InvoiceDate,

    TRY_CONVERT(DECIMAL(10,2), Price) AS Price,
    Customer_ID,
    Country,
    '2009_2010' AS Source_Data

INTO EcommerceCustomerAnalytics.dbo.RetailCombine

FROM EcommerceCustomerAnalytics.dbo.Year_2009_2010

UNION ALL

SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,

    COALESCE(
        TRY_CONVERT(DATETIME2, InvoiceDate, 120),
        TRY_CONVERT(DATETIME2, InvoiceDate, 105)
    ) AS InvoiceDate,

    TRY_CONVERT(DECIMAL(10,2), Price) AS Price,
    Customer_ID,
    Country,
    '2010_2011' AS Source_Data

FROM EcommerceCustomerAnalytics.dbo.Year_2010_2011;


/* =====================================================
   STEP 2: DATA QUALITY CHECKS
   Identify missing values and inspect records
===================================================== */

-- Total number of consolidated records

SELECT COUNT(*) AS Total_Records
FROM EcommerceCustomerAnalytics.dbo.RetailCombine;


-- Check missing descriptions

SELECT COUNT(*) AS Missing_Descriptions
FROM EcommerceCustomerAnalytics.dbo.RetailCombine
WHERE Description IS NULL;


-- Check missing customer IDs

SELECT COUNT(*) AS Missing_Customer_IDs
FROM EcommerceCustomerAnalytics.dbo.RetailCombine
WHERE Customer_ID IS NULL;


-- Check missing invoice dates

SELECT COUNT(*) AS Missing_InvoiceDates
FROM EcommerceCustomerAnalytics.dbo.RetailCombine
WHERE InvoiceDate IS NULL;


-- Check missing prices

SELECT COUNT(*) AS Missing_Prices
FROM EcommerceCustomerAnalytics.dbo.RetailCombine
WHERE Price IS NULL;


/* =====================================================
   STEP 3: IDENTIFY DUPLICATE RECORDS
===================================================== */

SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Price,
    Customer_ID,
    Country,
    COUNT(*) AS Duplicate_Values

FROM EcommerceCustomerAnalytics.dbo.RetailCombine

GROUP BY
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Price,
    Customer_ID,
    Country

HAVING COUNT(*) > 1;


/* =====================================================
   STEP 4: REMOVE DUPLICATE RECORDS
   Using CTE and ROW_NUMBER()
===================================================== */

-- Remove existing cleaned table when rerunning

IF OBJECT_ID('EcommerceCustomerAnalytics.dbo.DataCleaned', 'U') IS NOT NULL
    DROP TABLE EcommerceCustomerAnalytics.dbo.DataCleaned;


WITH Cleaned AS (

    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                Invoice,
                StockCode,
                Description,
                Quantity,
                InvoiceDate,
                Price,
                Customer_ID,
                Country

            ORDER BY (SELECT NULL)

        ) AS ROWSS

    FROM EcommerceCustomerAnalytics.dbo.RetailCombine
)

SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Price,
    Customer_ID,
    Country,
    Source_Data

INTO EcommerceCustomerAnalytics.dbo.DataCleaned

FROM Cleaned

WHERE ROWSS = 1;


/* =====================================================
   STEP 5: FINAL DATA VALIDATION
===================================================== */

-- Total records after duplicate removal

SELECT COUNT(*) AS Cleaned_Records
FROM EcommerceCustomerAnalytics.dbo.DataCleaned;


-- Check remaining duplicates

SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Price,
    Customer_ID,
    Country,
    COUNT(*) AS Duplicate_Count

FROM EcommerceCustomerAnalytics.dbo.DataCleaned

GROUP BY
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Price,
    Customer_ID,
    Country

HAVING COUNT(*) > 1;


-- Inspect final cleaned dataset

SELECT *
FROM EcommerceCustomerAnalytics.dbo.DataCleaned;


-- Compare records before and after cleaning

SELECT
    (SELECT COUNT(*)
     FROM EcommerceCustomerAnalytics.dbo.RetailCombine) AS Original_Records,

    (SELECT COUNT(*)
     FROM EcommerceCustomerAnalytics.dbo.DataCleaned) AS Cleaned_Records,

    (SELECT COUNT(*)
     FROM EcommerceCustomerAnalytics.dbo.RetailCombine)
    -
    (SELECT COUNT(*)
     FROM EcommerceCustomerAnalytics.dbo.DataCleaned) AS Duplicates_Removed;


/* =====================================================
   END OF SQL DATA CLEANING PIPELINE
===================================================== */
