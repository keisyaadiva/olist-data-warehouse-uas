-- ETL inkremental (upsert) dan fact_sales Gold

-- Data awal (target)
CREATE OR REPLACE TABLE `silver.sales_cdc` AS
SELECT * FROM `silver.sales_all`
WHERE order_date < '2018-01-01';

-- Batch delta: baris baru 2018 + 20 baris lama yang harganya dikoreksi
CREATE OR REPLACE TABLE `bronze.sales_delta` AS
SELECT * FROM `silver.sales_all`
WHERE order_date >= '2018-01-01'
UNION ALL
(SELECT * REPLACE (price + 1 AS price)
 FROM `silver.sales_cdc`
 WHERE order_date >= '2017-12-01'
 LIMIT 20);

-- Jumlah baris SEBELUM upsert 
SELECT COUNT(*) AS jumlah_sebelum FROM `silver.sales_cdc`;

-- Upsert inkremental (pengganti MERGE yang ditolak di Sandbox).
CREATE OR REPLACE TABLE `silver.sales_cdc` AS
SELECT * FROM `silver.sales_cdc` T
WHERE NOT EXISTS (
  SELECT 1 FROM `bronze.sales_delta` S WHERE S.sale_id = T.sale_id
)
UNION ALL
SELECT * FROM `bronze.sales_delta`;

-- Jumlah baris SESUDAH upsert 
SELECT COUNT(*) AS jumlah_sesudah FROM `silver.sales_cdc`;

-- Jalankan blok 21 SEKALI LAGI, lalu blok 30 sekali lagi.
CREATE OR REPLACE TABLE `silver.sales_cdc` AS
SELECT * FROM `silver.sales_cdc` T
WHERE NOT EXISTS (
  SELECT 1 FROM `bronze.sales_delta` S WHERE S.sale_id = T.sale_id
  )
UNION ALL
SELECT * FROM `bronze.sales_delta`;
SELECT COUNT(*) AS jumlah_sesudah FROM `silver.sales_cdc`;

-- Cek duplikat 
SELECT sale_id, COUNT(*) AS c
FROM `silver.sales_cdc`
GROUP BY sale_id
HAVING c > 1;

-- Tabel fakta penjualan Gold dari hasil upsert
CREATE OR REPLACE TABLE `gold.fact_sales` AS
SELECT s.sale_id, s.order_id, s.order_date, s.product_id, s.seller_id,
       s.customer_id, c.state AS customer_state,
       s.price AS revenue,
       s.freight_value,
       s.price + s.freight_value AS total_value,
       s.est_delivery_days
FROM `silver.sales_cdc` s
LEFT JOIN `silver.customers` c ON s.customer_id = c.customer_id;

-- Cek jumlah baris tiap tabel penjualan
SELECT 'sales_all' AS tabel, COUNT(*) AS baris FROM `silver.sales_all`
UNION ALL SELECT 'sales_cdc', COUNT(*) FROM `silver.sales_cdc`
UNION ALL SELECT 'fact_sales', COUNT(*) FROM `gold.fact_sales`;