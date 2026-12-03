-- Tabel agregat untuk dashboard Looker Studio

-- Tabel agregat bulanan 
CREATE OR REPLACE TABLE `gold.agg_bulanan` AS
SELECT
  DATE_TRUNC(f.order_date, MONTH) AS bulan,
  f.customer_state AS state,
  IFNULL(p.category_name, 'unknown') AS category_name,
  COUNT(*) AS qty_item,
  ROUND(SUM(f.revenue), 2) AS revenue,
  ROUND(SUM(f.freight_value), 2) AS ongkir,
  COUNTIF(r.review_score IS NOT NULL) AS qty_reviewed,
  COUNTIF(r.is_bad_review = 1) AS qty_bad
FROM `gold.fact_sales` f
LEFT JOIN `gold.dim_product` p ON f.product_id = p.product_id
LEFT JOIN `gold.fact_reviews` r ON f.order_id = r.order_id
GROUP BY 1, 2, 3;

-- Cek
SELECT COUNT(*) AS baris,
       ROUND(SUM(revenue), 2) AS total_revenue,
       SUM(qty_item) AS total_item
FROM `gold.agg_bulanan`;
