-- Optimasi: partisi dan cluster, uji bytes processed

-- Tabel besar sintetis (tanpa partisi) - sekitar 11,2 juta baris
CREATE OR REPLACE TABLE `gold.fact_sales_big` AS
SELECT f.* REPLACE (CONCAT(f.sale_id, '-', CAST(n AS STRING)) AS sale_id)
FROM `gold.fact_sales` f
CROSS JOIN UNNEST(GENERATE_ARRAY(1, 100)) AS n;

-- Tabel terpartisi dan ter-cluster
CREATE OR REPLACE TABLE `gold.fact_sales_big_part`
PARTITION BY order_date
CLUSTER BY customer_state, product_id AS
SELECT * REPLACE (DATE_ADD(order_date, INTERVAL 11 YEAR) AS order_date)
FROM `gold.fact_sales_big`;

-- Cek jumlah baris (keduanya harus 11210100)
SELECT 'fact_sales_big' AS tabel, COUNT(*) AS baris FROM `gold.fact_sales_big`
UNION ALL SELECT 'fact_sales_big_part', COUNT(*) FROM `gold.fact_sales_big_part`;

-- Query uji di tabel TANPA partisi
SELECT customer_state, ROUND(SUM(revenue), 2) AS revenue
FROM `gold.fact_sales_big`
WHERE order_date BETWEEN '2017-01-01' AND '2017-03-31'
  AND customer_state = 'SP'
GROUP BY customer_state;

-- Query uji yang sama di tabel TERPARTISI (tanggal +11 tahun)
SELECT customer_state, ROUND(SUM(revenue), 2) AS revenue
FROM `gold.fact_sales_big_part`
WHERE order_date BETWEEN '2028-01-01' AND '2028-03-31'
  AND customer_state = 'SP'
GROUP BY customer_state;
