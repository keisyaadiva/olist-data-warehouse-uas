-- OLAP: ROLLUP dan window function

-- Revenue per tahun, state, kategori (subtotal bertingkat)
SELECT d.year, c.state, p.category_name,
       ROUND(SUM(f.revenue), 2) AS revenue,
       ROUND(SUM(f.freight_value), 2) AS ongkir,
       COUNT(DISTINCT f.order_id) AS jumlah_order
FROM `gold.fact_sales` f
JOIN `gold.dim_date` d ON f.order_date = d.date_key
JOIN `gold.dim_customer` c ON f.customer_id = c.customer_id
JOIN `gold.dim_product` p ON f.product_id = p.product_id
GROUP BY ROLLUP (d.year, c.state, p.category_name)
ORDER BY d.year, c.state, p.category_name;

-- Revenue per tahun, kuartal, bulan
SELECT d.year, d.quarter, d.month,
       ROUND(SUM(f.revenue), 2) AS revenue,
       COUNT(DISTINCT f.order_id) AS jumlah_order
FROM `gold.fact_sales` f
JOIN `gold.dim_date` d ON f.order_date = d.date_key
GROUP BY ROLLUP (d.year, d.quarter, d.month)
ORDER BY d.year, d.quarter, d.month;

-- Rata-rata ongkir per state dan kategori
SELECT c.state, p.category_name,
       ROUND(AVG(f.freight_value), 2) AS rata_ongkir,
       COUNT(*) AS jumlah_item
FROM `gold.fact_sales` f
JOIN `gold.dim_customer` c ON f.customer_id = c.customer_id
JOIN `gold.dim_product` p ON f.product_id = p.product_id
GROUP BY ROLLUP (c.state, p.category_name)
ORDER BY c.state, p.category_name;

-- Rasio ulasan buruk per tahun dan state
SELECT d.year, f.customer_state,
       COUNTIF(r.review_score IS NOT NULL) AS item_berulasan,
       COUNTIF(r.is_bad_review = 1) AS item_ulasan_buruk,
       ROUND(SAFE_DIVIDE(COUNTIF(r.is_bad_review = 1),
                         COUNTIF(r.review_score IS NOT NULL)), 3) AS rasio_buruk
FROM `gold.fact_sales` f
JOIN `gold.dim_date` d ON f.order_date = d.date_key
LEFT JOIN `gold.fact_reviews` r ON f.order_id = r.order_id
GROUP BY ROLLUP (d.year, f.customer_state)
ORDER BY d.year, f.customer_state;

-- RANK: 3 kategori teratas di tiap state
SELECT customer_state, category_name, revenue, peringkat
FROM (
  SELECT f.customer_state, p.category_name,
         ROUND(SUM(f.revenue), 2) AS revenue,
         RANK() OVER (PARTITION BY f.customer_state ORDER BY SUM(f.revenue) DESC) AS peringkat
  FROM `gold.fact_sales` f
  JOIN `gold.dim_product` p ON f.product_id = p.product_id
  GROUP BY f.customer_state, p.category_name
)
WHERE peringkat <= 3
ORDER BY customer_state, peringkat;

-- LAG: pertumbuhan revenue bulanan
SELECT bulan, revenue,
       revenue - LAG(revenue) OVER (ORDER BY bulan) AS selisih_bulan_lalu,
       ROUND(SAFE_DIVIDE(revenue - LAG(revenue) OVER (ORDER BY bulan),
                         LAG(revenue) OVER (ORDER BY bulan)) * 100, 1) AS pertumbuhan_persen
FROM (
  SELECT DATE_TRUNC(order_date, MONTH) AS bulan, ROUND(SUM(revenue), 2) AS revenue
  FROM `gold.fact_sales`
  GROUP BY bulan
)
ORDER BY bulan;

-- Running total: revenue kumulatif per tahun
SELECT bulan, revenue,
       SUM(revenue) OVER (PARTITION BY EXTRACT(YEAR FROM bulan) ORDER BY bulan) AS revenue_kumulatif_tahun
FROM (
  SELECT DATE_TRUNC(order_date, MONTH) AS bulan, ROUND(SUM(revenue), 2) AS revenue
  FROM `gold.fact_sales`
  GROUP BY bulan
)
ORDER BY bulan;

-- Persentase kontribusi tiap state
SELECT customer_state, revenue,
       ROUND(revenue / SUM(revenue) OVER () * 100, 2) AS kontribusi_persen,
       ROUND(SUM(revenue) OVER (ORDER BY revenue DESC) / SUM(revenue) OVER () * 100, 2) AS kumulatif_persen
FROM (
  SELECT customer_state, ROUND(SUM(revenue), 2) AS revenue
  FROM `gold.fact_sales`
  GROUP BY customer_state
)
ORDER BY revenue DESC;
