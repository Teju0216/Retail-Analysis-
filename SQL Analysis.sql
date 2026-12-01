create database Sales;
use Sales;
show tables;
DESCRIBE transformed_data1;

-- Total Sales
SELECT SUM(`Sales (INR)`) AS Total_Sales
FROM transformed_data1;

-- Total Profit
SELECT SUM(`Profit (INR)`) AS Total_Profit
FROM transformed_data1;

-- Total Order
SELECT COUNT(DISTINCT `Order ID`) AS Total_Orders
FROM transformed_data1;

-- Total Customer
SELECT COUNT(DISTINCT `Customer ID`) AS Total_Customers
FROM transformed_data1;

-- Average Order values
SELECT
    ROUND(
        SUM(`Sales (INR)`) /
        COUNT(DISTINCT `Order ID`),
        2
    ) AS Average_Order_Value
FROM transformed_data1;

-- Sales by Category
SELECT
    `Product Category`,
    SUM(`Sales (INR)`) AS Total_Sales
FROM transformed_data1
GROUP BY `Product Category`
ORDER BY Total_Sales DESC;


-- Sales by Region
SELECT
    Region,
    SUM(`Sales (INR)`) AS Total_Sales
FROM transformed_data1
GROUP BY Region
ORDER BY Total_Sales DESC;

-- Profit by Category
SELECT
   `Product Category`,
    SUM(`Profit (INR)`) AS Total_Profit
FROM transformed_data1
GROUP BY `Product Category`
ORDER BY Total_Profit DESC;


-- Profit by Region
SELECT
   Region,
    SUM(`Profit (INR)`) AS Total_Profit
FROM transformed_data1
GROUP BY Region
ORDER BY Total_Profit DESC;

-- Sales by month  
SELECT
    DATE_FORMAT(`Order Date`, '%Y-%m') AS Month,
    SUM(`Sales (INR)`) AS Monthly_Sales
FROM transformed_data1
GROUP BY DATE_FORMAT(`Order Date`, '%Y-%m')
ORDER BY Month;

-- Top 10 Customer by sales
SELECT
    `Customer ID`,
    SUM(`Sales (INR)`) AS Total_Sales
FROM transformed_data1
GROUP BY `Customer ID`
ORDER BY Total_Sales DESC
LIMIT 10;

-- Repeat Customers
SELECT
    `Customer ID`,
    COUNT(DISTINCT `Order ID`) AS Total_Orders
FROM transformed_data1
GROUP BY `Customer ID`
HAVING COUNT(DISTINCT `Order ID`) > 1
ORDER BY Total_Orders DESC;


-- Average Customer Spending
SELECT
    AVG(Customer_Spending) AS Average_Customer_Spending
FROM (
    SELECT
        `Customer ID`,
        SUM(`Sales (INR)`) AS Customer_Spending
    FROM transformed_data1
    GROUP BY `Customer ID`
) AS Customer_Totals;

-- top products
SELECT
    `Product Name`,
    SUM(`Sales (INR)`) AS Total_Sales
FROM transformed_data1
GROUP BY `Product Name`
ORDER BY Total_Sales DESC
LIMIT 10;

-- bottom products
SELECT
    `Product Name`,
    SUM(`Sales (INR)`) AS Total_Sales
FROM transformed_data1
GROUP BY `Product Name`
ORDER BY Total_Sales ASC
LIMIT 10;

-- Most profitable products
SELECT
    `Product Name`,
    SUM(`Sales (INR)`) AS Total_Sales,
    SUM(`Profit (INR)`) AS Total_Profit
FROM transformed_data1
GROUP BY `Product Name`
ORDER BY Total_Profit DESC
LIMIT 10;


-- Custumor Ranking by total sales
SELECT
    `Customer ID`,
    `Customer Name`,
    SUM(`Sales (INR)`) AS Total_Sales,
    RANK() OVER (
        ORDER BY SUM(`Sales (INR)`) DESC
    ) AS Customer_Rank
FROM transformed_data1
GROUP BY `Customer ID`, `Customer Name`;

-- Product ranking by total profit
SELECT
    `Product Name`,
    SUM(`Profit (INR)`) AS Total_Profit,
    RANK() OVER (
        ORDER BY SUM(`Profit (INR)`) DESC
    ) AS Product_Rank
FROM transformed_data1
GROUP BY `Product Name`;

-- Monthly Sales

WITH Monthly_Sales AS (
    SELECT
        DATE_FORMAT(
            STR_TO_DATE(`Order Date`, '%Y-%m-%d'),
            '%Y-%m'
        ) AS Sales_Month,
        SUM(`Sales (INR)`) AS Total_Sales
    FROM transformed_data1
    GROUP BY DATE_FORMAT(
        STR_TO_DATE(`Order Date`, '%Y-%m-%d'),
        '%Y-%m'
    )
),
Previous_Month AS (
    SELECT
        Sales_Month,
        Total_Sales,
        LAG(Total_Sales) OVER (
            ORDER BY Sales_Month
        ) AS Previous_Sales
    FROM Monthly_Sales
)
SELECT
    Sales_Month,
    Total_Sales,
    Previous_Sales,
    ROUND(
        (Total_Sales - Previous_Sales)
        / NULLIF(Previous_Sales, 0) * 100,
        2
    ) AS Growth_Percentage
FROM Previous_Month
ORDER BY Sales_Month;

-- Category Ranking
SELECT
    `Product Category`,
    SUM(`Sales (INR)`) AS Total_Sales,
    RANK() OVER (
        ORDER BY SUM(`Sales (INR)`) DESC
    ) AS Category_Rank
FROM transformed_data1
GROUP BY `Product Category`;



