-- ================================================================
--  Business Questions 1–5
--  Theme: Sales Filtering & Category Performance
-- ================================================================


-- ----------------------------------------------------------------
--  Q1 — Sales on a Specific Date
--  Business question: What transactions happened on 2022-11-05?
--  Use case : Daily sales audit / end-of-day report.
-- ----------------------------------------------------------------
SELECT
    transactions_id,
    customer_id,
    sale_date,
    category,
    total_sales
FROM retail_sales
WHERE sale_date = '2022-11-05'
ORDER BY transactions_id;


-- ----------------------------------------------------------------
--  Q2 — Clothing Sales in November 2022
--  Business question: How many clothing transactions with
--                     quantity >= 4 were made in Nov 2022?
--  Use case : Monthly stock movement review for clothing dept.
-- ----------------------------------------------------------------
SELECT
    transactions_id,
    customer_id,
    sale_date,
    quantiy,
    total_sales
FROM retail_sales
WHERE
    category = 'Clothing'
    AND TO_CHAR(sale_date, 'YYYY-MM') = '2022-11'
    AND quantiy >= 4
ORDER BY sale_date;


-- ----------------------------------------------------------------
--  Q3 — Total Sales and Order Count by Category
--  Business question: Which category generates the most revenue?
--  Use case : Category performance comparison for buying decisions.
-- ----------------------------------------------------------------
SELECT
    category,
    SUM(total_sales)  AS total_revenue,
    COUNT(*)          AS total_orders
FROM retail_sales
GROUP BY category
ORDER BY total_revenue DESC;


-- ----------------------------------------------------------------
--  Q4 — Average Customer Age in the Beauty Category
--  Business question: Who is the typical Beauty customer by age?
--  Use case : Target audience profiling for marketing campaigns.
-- ----------------------------------------------------------------
SELECT
    ROUND(AVG(age), 2) AS avg_customer_age
FROM retail_sales
WHERE category = 'Beauty';


-- ----------------------------------------------------------------
--  Q5 — High-Value Transactions (Total Sales > 1000)
--  Business question: Which transactions were high-value purchases?
--  Use case : Identify premium buyers for loyalty programs.
-- ----------------------------------------------------------------
SELECT
    transactions_id,
    customer_id,
    category,
    total_sales
FROM retail_sales
WHERE total_sales > 1000
ORDER BY total_sales DESC;
