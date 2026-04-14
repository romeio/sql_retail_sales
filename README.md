# Retail Sales Analysis — SQL Project

![Retail Sales Banner](retail_banner.png)

## The Story

A retail store has been collecting transaction data across three product categories — **Beauty**, **Clothing**, and **Electronics**. The data covers hundreds of customers, multiple months, and every hour of the business day.

The store's management wants answers to one core question:

> *"Who is buying what, when, and how much — and what should we do about it?"*

This project works through that question step by step using PostgreSQL. Starting from raw, unclean data, we move through exploration, filtering, aggregation, and finally to time-based intelligence — building a complete picture of the store's sales performance.

---

## Dataset

| Column | Description |
|---|---|
| `transactions_id` | Unique ID for each sale |
| `sale_date` | Date of the transaction |
| `sale_time` | Time of the transaction |
| `customer_id` | Unique customer identifier |
| `gender` | Customer gender |
| `age` | Customer age |
| `category` | Product category (Beauty / Clothing / Electronics) |
| `quantiy` | Units purchased |
| `price_per_unit` | Price of a single unit |
| `cogs` | Cost of goods sold |
| `total_sales` | Total sale value |

---

## Project Workflow

```
Raw Data
   │
   ▼
Step 1 — Data Cleaning        Remove 10 rows with NULL values
   │
   ▼
Step 2 — Exploratory Analysis Understand size, shape, and categories
   │
   ▼
Step 3 — Business Questions   Answer 10 real analytical questions
   │
   ▼
Step 4 — Insights             Draw conclusions for decision-making
```

---

## Step 1 — Data Cleaning

Before any analysis, the data had **10 rows with NULL values** in critical columns like `price_per_unit`, `quantiy`, and `total_sales`. Keeping them would silently corrupt any aggregation.

```sql
DELETE FROM retail_sales
WHERE
    category       IS NULL
    OR price_per_unit IS NULL
    OR quantiy        IS NULL
    OR cogs           IS NULL
    OR total_sales    IS NULL;
```

> Full script → [`queries/00_data_cleaning.sql`](queries/00_data_cleaning.sql)

---

## Step 2 — Exploratory Analysis

Three baseline questions before diving into business problems:

| Question | Result |
|---|---|
| Total transactions | *run query to check* |
| Unique customers | **155 customers** |
| Product categories | **3 categories** |

```sql
-- Total sales
SELECT COUNT(*) AS total_sales FROM retail_sales;

-- Unique customers
SELECT COUNT(DISTINCT customer_id) AS total_customers FROM retail_sales;

-- Categories
SELECT COUNT(DISTINCT category) AS total_categories FROM retail_sales;
```

> Full script → [`queries/01_exploratory_analysis.sql`](queries/01_exploratory_analysis.sql)

---

## Step 3 — Business Questions & Answers

### Part A — Sales Filtering & Category Performance

---

**Q1 — What transactions happened on a specific date?**

Management needs a daily sales log for `2022-11-05` to audit that day's activity.

```sql
SELECT transactions_id, customer_id, sale_date, category, total_sales
FROM retail_sales
WHERE sale_date = '2022-11-05'
ORDER BY transactions_id;
```

---

**Q2 — Which clothing transactions had quantity ≥ 4 in November 2022?**

The buying team needs to understand stock movement for clothing during that month.

```sql
SELECT transactions_id, customer_id, sale_date, quantiy, total_sales
FROM retail_sales
WHERE
    category = 'Clothing'
    AND TO_CHAR(sale_date, 'YYYY-MM') = '2022-11'
    AND quantiy >= 4
ORDER BY sale_date;
```

---

**Q3 — Which category generates the most revenue?**

A single query that ranks all three categories by total revenue and order count.

```sql
SELECT
    category,
    SUM(total_sales) AS total_revenue,
    COUNT(*)         AS total_orders
FROM retail_sales
GROUP BY category
ORDER BY total_revenue DESC;
```

---

**Q4 — What is the average age of a Beauty customer?**

Marketing wants to know the typical Beauty buyer's age to tailor ad campaigns.

```sql
SELECT ROUND(AVG(age), 2) AS avg_customer_age
FROM retail_sales
WHERE category = 'Beauty';
```

---

**Q5 — Which transactions exceeded 1000 in total sales?**

Identify premium purchases to target high-value customers for loyalty rewards.

```sql
SELECT transactions_id, customer_id, category, total_sales
FROM retail_sales
WHERE total_sales > 1000
ORDER BY total_sales DESC;
```

> Full script → [`queries/02_sales_filtering_and_categories.sql`](queries/02_sales_filtering_and_categories.sql)

---

### Part B — Customer Behavior, Trends & Time Intelligence

---

**Q6 — How do male and female customers differ across categories?**

Gender-based breakdown reveals which segment drives each product category.

```sql
SELECT
    category,
    gender,
    COUNT(transactions_id) AS total_transactions
FROM retail_sales
GROUP BY category, gender
ORDER BY category, gender;
```

---

**Q7 — Which month had the highest average sale in each year?**

Uses a window function (`RANK`) to isolate the top-performing month per year — useful for planning seasonal campaigns and inventory budgets.

```sql
SELECT year, month_date, avg_total_sales
FROM (
    SELECT
        EXTRACT(YEAR  FROM sale_date)  AS year,
        EXTRACT(MONTH FROM sale_date)  AS month_date,
        AVG(total_sales)               AS avg_total_sales,
        RANK() OVER (
            PARTITION BY EXTRACT(YEAR FROM sale_date)
            ORDER BY AVG(total_sales) DESC
        )                              AS ranked
    FROM retail_sales
    GROUP BY year, month_date
) AS monthly_ranked
WHERE ranked = 1
ORDER BY year;
```

---

**Q8 — Who are the top 5 customers by total spending?**

Simple but powerful — knowing your highest-value customers is the first step in any retention strategy.

```sql
SELECT customer_id, SUM(total_sales) AS total_spent
FROM retail_sales
GROUP BY customer_id
ORDER BY total_spent DESC
LIMIT 5;
```

---

**Q9 — How many unique customers bought from each category?**

Measures the actual reach of each category — a category can have high revenue but low unique buyers, signaling repeat purchases rather than wide adoption.

```sql
SELECT
    category,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM retail_sales
GROUP BY category
ORDER BY unique_customers DESC;
```

---

**Q10 — When during the day do most orders happen?**

Uses a CTE to classify every transaction into Morning / Afternoon / Evening, then counts orders per shift. Directly informs staffing and scheduling decisions.

```sql
WITH hourly_sales AS (
    SELECT *,
        CASE
            WHEN EXTRACT(HOUR FROM sale_time) < 12              THEN 'Morning'
            WHEN EXTRACT(HOUR FROM sale_time) BETWEEN 12 AND 17 THEN 'Afternoon'
            ELSE 'Evening'
        END AS shift
    FROM retail_sales
)
SELECT shift, COUNT(*) AS total_orders
FROM hourly_sales
GROUP BY shift
ORDER BY total_orders DESC;
```

> Full script → [`queries/03_customer_behavior_and_trends.sql`](queries/03_customer_behavior_and_trends.sql)

---

## Key Insights

| Finding | Business Action |
|---|---|
| 3 categories with distinct revenue profiles | Allocate marketing budget by category performance |
| Beauty category has a defined age demographic | Run age-targeted ads for Beauty products |
| Best-selling month varies by year | Build flexible seasonal inventory plans |
| Top 5 customers drive outsized revenue | Create a VIP loyalty tier |
| One shift has the most orders | Staff peak hours more heavily |

---

## SQL Techniques Used

| Technique | Where Used |
|---|---|
| `WHERE` with date filtering | Q1, Q2 |
| `TO_CHAR` for month formatting | Q2 |
| `GROUP BY` + `SUM` / `COUNT` | Q3, Q6, Q8, Q9 |
| `AVG` + `ROUND` | Q4, Q7 |
| Subquery in `FROM` | Q7 |
| `RANK() OVER (PARTITION BY ...)` | Q7 |
| `CTE` (`WITH ... AS`) | Q10 |
| `CASE WHEN` | Q10 |
| `COUNT(DISTINCT ...)` | EDA, Q9 |
| `DELETE` with multi-condition `WHERE` | Cleaning |

---

## Repository Structure

```
retail-sales-analysis/
│
├── README.md                               ← You are here
├── retail_banner.png                       ← Project banner
│
├── schema/
│   └── create_table.sql                    ← Table definition
│
└── queries/
    ├── 00_data_cleaning.sql                ← Remove NULL rows
    ├── 01_exploratory_analysis.sql         ← EDA baseline
    ├── 02_sales_filtering_and_categories.sql  ← Q1–Q5
    └── 03_customer_behavior_and_trends.sql    ← Q6–Q10
```

---

## How to Run

1. Create a PostgreSQL database:
   ```sql
   CREATE DATABASE retail_sales_db;
   ```
2. Run the schema file:
   ```bash
   psql -d retail_sales_db -f schema/create_table.sql
   ```
3. Load your data (CSV import or manual inserts)
4. Run cleaning → EDA → queries in order

---

## Tools

- **PostgreSQL 15** — database engine
- **pgAdmin 4** — query editor
- **Git & GitHub** — version control

---

## Author

**Ramy**
Data Analyst | SQL · Python · Power BI · dbt
📧 Contact via email
