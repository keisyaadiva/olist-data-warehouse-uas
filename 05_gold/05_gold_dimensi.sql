-- Gold: dimensi dan fact_reviews

-- Dimensi
CREATE OR REPLACE TABLE `gold.dim_customer` AS SELECT * FROM `silver.customers`;
CREATE OR REPLACE TABLE `gold.dim_product` AS SELECT * FROM `silver.products`;
CREATE OR REPLACE TABLE `gold.dim_seller` AS SELECT * FROM `silver.sellers`;

-- fact_reviews
CREATE OR REPLACE TABLE `gold.fact_reviews` AS
SELECT order_id, review_score,
       IF(review_score <= 2, 1, 0) AS is_bad_review,
       DATE(review_ts) AS review_date
FROM `silver.reviews`
WHERE review_score IS NOT NULL;

-- dim_date
CREATE OR REPLACE TABLE `gold.dim_date` AS
SELECT d AS date_key, EXTRACT(YEAR FROM d) AS year, EXTRACT(QUARTER FROM d) AS quarter,
       EXTRACT(MONTH FROM d) AS month, FORMAT_DATE('%B', d) AS month_name
FROM UNNEST(GENERATE_DATE_ARRAY('2016-01-01', '2018-12-31')) AS d;
