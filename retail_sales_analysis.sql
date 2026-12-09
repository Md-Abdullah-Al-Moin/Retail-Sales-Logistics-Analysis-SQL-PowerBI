-- ============================================================================
-- Project: Retail Sales & Logistics Performance Analysis
-- Tool: MS SQL Server (T-SQL)
-- Author: Md. Abdullah Al Moin
-- Description: Exploratory data analysis, KPI computation, product/category 
--              breakdown, customer ranking, and shipping efficiency metrics.
-- ============================================================================

-- 1. Data Inspection & Schema Exploration
-- Preview the dataset structure and records
SELECT TOP 10 * 
FROM Retail_db;

-- Retrieve all column names from the table schema
SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Retail_db';

-- Count total number of records in the dataset
SELECT COUNT(*) AS Total_Rows
FROM Retail_db;


-- 2. Core Business KPIs
-- Calculate overall Total Sales across all transactions
SELECT ROUND(SUM(Sales), 2) AS Total_Sales
FROM Retail_db;

-- Count total unique orders placed
SELECT COUNT(DISTINCT Order_ID) AS Total_Orders
FROM Retail_db;

-- Calculate Average Order Value (AOV)
SELECT 
    ROUND(SUM(Sales) / COUNT(DISTINCT Order_ID), 2) AS Average_Order_Value
FROM Retail_db;


-- 3. Regional & Category Sales Performance
-- Total sales breakdown by Region
SELECT
    Region,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM Retail_db
GROUP BY Region
ORDER BY Total_Sales DESC;

-- Total sales and percentage revenue contribution by Product Category
SELECT
    Category,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(
        SUM(Sales) * 100.0 / SUM(SUM(Sales)) OVER(), 
        2
    ) AS Sales_Percentage
FROM Retail_db
GROUP BY Category
ORDER BY Total_Sales DESC;

-- Cross-dimensional sales analysis across Regions and Categories
SELECT
    Region,
    Category,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM Retail_db
GROUP BY
    Region,
    Category
ORDER BY
    Total_Sales DESC;

-- List all active regions serving each product category
SELECT 
    Category, 
    STRING_AGG(Region, ', ') AS Active_Regions
FROM (
    SELECT DISTINCT Category, Region
    FROM Retail_db
) AS T
GROUP BY Category;


-- 4. Top Products & High-Value Customers
-- Identify Top 10 revenue-generating products
SELECT TOP 10
    Product_Name,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM Retail_db
GROUP BY Product_Name
ORDER BY Total_Sales DESC;

-- Identify Top 10 customers by total spending and order frequency
SELECT TOP 10
    Customer_Name,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM Retail_db
GROUP BY Customer_ID, Customer_Name
ORDER BY Total_Sales DESC;


-- 5. Shipping & Logistics Efficiency
-- Calculate average delivery duration (in days) across different shipping modes
SELECT
    Ship_Mode,
    ROUND(
        AVG(CAST(DATEDIFF(DAY, Order_Date, Ship_Date) AS FLOAT)), 
        2
    ) AS Average_Shipping_Days
FROM Retail_db
GROUP BY Ship_Mode
ORDER BY Average_Shipping_Days;