-- BigQuery ML: fitur, model, evaluasi, prediksi

-- Tabel fitur dan label
CREATE OR REPLACE TABLE `gold.ml_features` AS
WITH item_m AS (
  SELECT
    DATE_TRUNC(f.order_date, MONTH) AS bulan,
    IFNULL(p.category_name, 'unknown') AS category_name,
    f.customer_state,
    COUNT(*) AS qty_item,
    ROUND(SUM(f.revenue), 2) AS revenue,
    ROUND(AVG(f.revenue), 2) AS avg_price,
    ROUND(AVG(f.freight_value), 2) AS avg_freight,
    ROUND(AVG(f.est_delivery_days), 1) AS avg_est_days,
    ROUND(AVG(p.weight_g), 0) AS avg_weight_g,
    COUNT(DISTINCT f.customer_id) AS jml_pelanggan,
    COUNT(DISTINCT f.seller_id) AS jml_seller,
    COUNTIF(r.review_score IS NOT NULL) AS qty_reviewed,
    COUNTIF(r.is_bad_review = 1) AS qty_bad
  FROM `gold.fact_sales` f
  LEFT JOIN `gold.dim_product` p ON f.product_id = p.product_id
  LEFT JOIN `gold.fact_reviews` r ON f.order_id = r.order_id
  GROUP BY 1, 2, 3
)
SELECT
  bulan, category_name, customer_state,
  IF(SAFE_DIVIDE(qty_bad, qty_reviewed) >= 0.20, 1, 0) AS is_risky,
  SAFE_DIVIDE(qty_bad, qty_reviewed) AS bad_rate,
  qty_reviewed,
  qty_item, revenue, avg_price, avg_freight, avg_est_days, avg_weight_g,
  jml_pelanggan, jml_seller
FROM item_m
WHERE qty_reviewed >= 10;

-- Cek proporsi label (hasil di datamu: sekitar 0,314 dari 2259 baris)
SELECT AVG(is_risky) AS proporsi_risiko, COUNT(*) AS jumlah_baris
FROM `gold.ml_features`;

-- Cek pembagian data latih dan uji
SELECT IF(bulan < '2018-01-01', 'latih (2016-2017)', 'uji (2018)') AS bagian,
       COUNT(*) AS baris,
       ROUND(AVG(is_risky), 3) AS proporsi_risiko
FROM `gold.ml_features`
GROUP BY bagian;

-- Latih model (kolom bad_rate dan qty_reviewed dikeluarkan agar tidak bocor)
CREATE OR REPLACE MODEL `gold.model_risiko_review`
OPTIONS (model_type = 'LOGISTIC_REG',
         input_label_cols = ['is_risky'],
         auto_class_weights = TRUE) AS
SELECT * EXCEPT (bulan, bad_rate, qty_reviewed)
FROM `gold.ml_features`
WHERE bulan < '2018-01-01';

-- Evaluasi pada data uji 2018
SELECT precision, recall, accuracy, f1_score, roc_auc
FROM ML.EVALUATE(MODEL `gold.model_risiko_review`,
  (SELECT * EXCEPT (bulan, bad_rate, qty_reviewed)
   FROM `gold.ml_features`
   WHERE bulan >= '2018-01-01'));

-- Evaluasi versi dibulatkan (lebih rapi untuk screenshot)
SELECT ROUND(precision, 3) AS precision, ROUND(recall, 3) AS recall,
       ROUND(accuracy, 3) AS accuracy, ROUND(f1_score, 3) AS f1_score,
       ROUND(roc_auc, 3) AS roc_auc
FROM ML.EVALUATE(MODEL `gold.model_risiko_review`,
  (SELECT * EXCEPT (bulan, bad_rate, qty_reviewed)
   FROM `gold.ml_features`
   WHERE bulan >= '2018-01-01'));

-- Simpan prediksi ke tabel Gold
CREATE OR REPLACE TABLE `gold.hasil_prediksi` AS
SELECT bulan, category_name, customer_state,
       is_risky AS aktual,
       predicted_is_risky,
       (SELECT p.prob FROM UNNEST(predicted_is_risky_probs) p WHERE p.label = 1) AS probabilitas_risiko
FROM ML.PREDICT(MODEL `gold.model_risiko_review`,
  (SELECT * FROM `gold.ml_features` WHERE bulan >= '2018-01-01'));

-- Cek isi hasil_prediksi
SELECT COUNT(*) AS baris,
       COUNTIF(probabilitas_risiko > 0.5) AS berisiko_tinggi,
       ROUND(AVG(probabilitas_risiko), 3) AS rata_probabilitas
FROM `gold.hasil_prediksi`;

-- Lihat 10 prediksi paling berisiko
SELECT * FROM `gold.hasil_prediksi`
ORDER BY probabilitas_risiko DESC
LIMIT 10;