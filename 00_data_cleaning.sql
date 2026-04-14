-- ================================================================
--  Data Cleaning
--  Step: Remove rows with NULL values in critical columns
--  Why : Null values in price, quantity, or sales would distort
--        any aggregation or calculation downstream.
-- ================================================================

-- First, inspect how many rows contain nulls
SELECT COUNT(*) AS rows_with_nulls
FROM retail_sales
WHERE
    category       IS NULL
    OR price_per_unit IS NULL
    OR quantiy        IS NULL
    OR cogs           IS NULL
    OR total_sales    IS NULL;

-- After confirming the count (10 rows), delete them
DELETE FROM retail_sales
WHERE
    category       IS NULL
    OR price_per_unit IS NULL
    OR quantiy        IS NULL
    OR cogs           IS NULL
    OR total_sales    IS NULL;
