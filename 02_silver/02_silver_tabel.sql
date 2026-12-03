-- Tabel Silver: bersih, bertipe benar, tanpa duplikat

-- silver.customers
CREATE OR REPLACE TABLE `silver.customers` AS
SELECT
  customer_id,
  customer_unique_id,
  LPAD(CAST(customer_zip_code_prefix AS STRING), 5, '0') AS zip_prefix,
  INITCAP(customer_city) AS city,
  UPPER(customer_state) AS state
FROM (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY customer_id) AS rn
  FROM `bronze.customers`
)
WHERE rn = 1;

-- silver.sellers
CREATE OR REPLACE TABLE `silver.sellers` AS
SELECT
  seller_id,
  LPAD(CAST(seller_zip_code_prefix AS STRING), 5, '0') AS zip_prefix,
  INITCAP(seller_city) AS city,
  UPPER(seller_state) AS state
FROM (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY seller_id ORDER BY seller_id) AS rn
  FROM `bronze.sellers`
)
WHERE rn = 1;

-- silver.products 
CREATE OR REPLACE TABLE `silver.products` AS
SELECT
  p.product_id,
  COALESCE(t.string_field_1, p.product_category_name, 'unknown') AS category_name,
  SAFE_CAST(p.product_weight_g AS FLOAT64) AS weight_g,
  SAFE_CAST(p.product_photos_qty AS INT64) AS photos_qty
FROM (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY product_id ORDER BY product_id) AS rn
  FROM `bronze.products`
) p
LEFT JOIN (
  SELECT string_field_0, string_field_1
  FROM `bronze.category_translation`
  WHERE string_field_0 != 'product_category_name'
) t
  ON p.product_category_name = t.string_field_0
WHERE p.rn = 1;

-- silver.orders
CREATE OR REPLACE TABLE `silver.orders` AS
SELECT
  order_id,
  customer_id,
  order_status,
  SAFE_CAST(CAST(order_purchase_timestamp AS STRING) AS TIMESTAMP) AS purchase_ts,
  SAFE_CAST(CAST(order_delivered_customer_date AS STRING) AS TIMESTAMP) AS delivered_ts,
  SAFE_CAST(CAST(order_estimated_delivery_date AS STRING) AS TIMESTAMP) AS estimated_ts
FROM (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_id) AS rn
  FROM `bronze.orders`
)
WHERE rn = 1;

-- silver.reviews 
CREATE OR REPLACE TABLE `silver.reviews` AS
SELECT
  order_id,
  SAFE_CAST(review_score AS INT64) AS review_score,
  SAFE_CAST(CAST(review_creation_date AS STRING) AS TIMESTAMP) AS review_ts
FROM (
  SELECT *, ROW_NUMBER() OVER (
    PARTITION BY order_id ORDER BY CAST(review_answer_timestamp AS STRING) DESC) AS rn
  FROM `bronze.order_reviews`
)
WHERE rn = 1;

-- silver.sales_all 
CREATE OR REPLACE TABLE `silver.sales_all` AS
SELECT
  CONCAT(i.order_id, '-', CAST(i.order_item_id AS STRING)) AS sale_id,
  i.order_id,
  i.order_item_id AS line_item,
  DATE(o.purchase_ts) AS order_date,
  i.product_id,
  i.seller_id,
  o.customer_id,
  o.order_status,
  SAFE_CAST(i.price AS NUMERIC) AS price,
  SAFE_CAST(i.freight_value AS NUMERIC) AS freight_value,
  TIMESTAMP_DIFF(o.estimated_ts, o.purchase_ts, DAY) AS est_delivery_days
FROM (
  SELECT *, ROW_NUMBER() OVER (
    PARTITION BY order_id, order_item_id ORDER BY order_id) AS rn
  FROM `bronze.order_items`
) i
JOIN `silver.orders` o ON i.order_id = o.order_id
WHERE i.rn = 1
  AND o.order_status NOT IN ('canceled', 'unavailable')
  AND o.purchase_ts IS NOT NULL;

-- Cek: kedua angka harus sama (tidak ada duplikat)
SELECT COUNT(*) AS total, COUNT(DISTINCT sale_id) AS unik
FROM `silver.sales_all`;

-- Cek kategori sudah berbahasa Inggris
SELECT category_name, COUNT(*) AS jumlah
FROM `silver.products`
GROUP BY category_name
ORDER BY jumlah DESC
LIMIT 10;
