-- ================================================================
--  Business Questions 6–10
--  Theme: Customer Behavior, Trends & Time Intelligence
-- ================================================================


-- ----------------------------------------------------------------
--  Q6 — Transactions by Gender in Each Category
--  Business question: How do male and female customers differ
--                     in purchasing behavior across categories?
--  Use case : Gender-based segmentation for targeted promotions.
-- ----------------------------------------------------------------
SELECT
    category,
    gender,
    COUNT(transactions_id) AS total_transactions
FROM retail_sales
GROUP BY category, gender
ORDER BY category, gender;


-- ----------------------------------------------------------------
--  Q7 — Best Selling Month per Year (by Average Sales)
--  Business question: Which month had the highest average sale
--                     amount in each year?
--  Use case : Identify seasonal peaks to plan inventory & budget.
-- ----------------------------------------------------------------
SELECT
    year,
    month_date,
    avg_total_sales
FROM (
    SELECT
        EXTRACT(YEAR  FROM sale_date)   AS year,
        EXTRACT(MONTH FROM sale_date)   AS month_date,
        AVG(total_sales)                AS avg_total_sales,
        RANK() OVER (
            PARTITION BY EXTRACT(YEAR FROM sale_date)
            ORDER BY AVG(total_sales) DESC
        )                               AS ranked
    FROM retail_sales
    GROUP BY year, month_date
) AS monthly_ranked
WHERE ranked = 1
ORDER BY year;


-- ----------------------------------------------------------------
--  Q8 — Top 5 Customers by Total Spending
--  Business question: Who are our highest-value customers?
--  Use case : VIP customer identification for rewards programs.
-- ----------------------------------------------------------------
SELECT
    customer_id,
    SUM(total_sales) AS total_spent
FROM retail_sales
GROUP BY customer_id
ORDER BY total_spent DESC
LIMIT 5;


-- ----------------------------------------------------------------
--  Q9 — Unique Customers per Category
--  Business question: How many distinct customers bought from
--                     each product category?
--  Use case : Measure category reach and cross-sell potential.
-- ----------------------------------------------------------------
SELECT
    category,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM retail_sales
GROUP BY category
ORDER BY unique_customers DESC;


-- ----------------------------------------------------------------
--  Q10 — Orders by Time Shift
--  Business question: When during the day do most sales happen —
--                     Morning, Afternoon, or Evening?
--  Use case : Optimize staffing schedules based on peak hours.
--
--  Shift definition:
--    Morning   → before 12:00
--    Afternoon → 12:00 to 17:00
--    Evening   → after 17:00
-- ----------------------------------------------------------------
WITH hourly_sales AS (
    SELECT
        *,
        CASE
            WHEN EXTRACT(HOUR FROM sale_time) < 12             THEN 'Morning'
            WHEN EXTRACT(HOUR FROM sale_time) BETWEEN 12 AND 17 THEN 'Afternoon'
            ELSE 'Evening'
        END AS shift
    FROM retail_sales
)

SELECT
    shift,
    COUNT(*) AS total_orders
FROM hourly_sales
GROUP BY shift
ORDER BY total_orders DESC;
