-- ================================================================
--  Retail Sales Analysis — Database Schema
--  Project  : Retail Sales Data Analysis
--  Database : PostgreSQL
--  Author   : Ramy
-- ================================================================

DROP TABLE IF EXISTS retail_sales;

CREATE TABLE retail_sales (
    transactions_id  SERIAL       PRIMARY KEY,
    sale_date        DATE         NOT NULL,
    sale_time        TIME         NOT NULL,
    customer_id      INT,
    gender           VARCHAR(10),
    age              INT,
    category         VARCHAR(50),
    quantiy          INT,
    price_per_unit   NUMERIC(10,2),
    cogs             NUMERIC(10,2),
    total_sales      NUMERIC(10,2)
);
