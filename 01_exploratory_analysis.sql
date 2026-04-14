-- ================================================================
--  Exploratory Data Analysis (EDA)
--  Goal : Understand the dataset before diving into analysis.
--         Answer the three baseline questions every analyst
--         should ask first: How much? How many? What kinds?
-- ================================================================

-- ---------------------------------------------------------------
-- 1. How many sales transactions do we have in total?
-- ---------------------------------------------------------------
SELECT COUNT(*) AS total_sales
FROM retail_sales;
-- Result: gives us the total volume of transactions to work with


-- ---------------------------------------------------------------
-- 2. How many unique customers exist in the dataset?
-- ---------------------------------------------------------------
SELECT COUNT(DISTINCT customer_id) AS total_customers
FROM retail_sales;
-- Result: 155 unique customers


-- ---------------------------------------------------------------
-- 3. How many product categories are sold?
-- ---------------------------------------------------------------
SELECT COUNT(DISTINCT category) AS total_categories
FROM retail_sales;
-- Result: 3 categories (Beauty, Clothing, Electronics)


-- ---------------------------------------------------------------
-- 4. What are the actual category names?
-- ---------------------------------------------------------------
SELECT DISTINCT category
FROM retail_sales
ORDER BY category;
