-- Keamanan: view bermasking untuk data pelanggan

-- View bermasking
CREATE OR REPLACE VIEW `gold.v_customer_masked` AS
SELECT
  customer_id,
  CONCAT(SUBSTR(customer_unique_id, 1, 4), '***') AS customer_unique_masked,
  CONCAT(SUBSTR(zip_prefix, 1, 2), '***') AS zip_masked,
  state
FROM `gold.dim_customer`;

-- Data ASLI (ID lengkap, kode pos, kota)
SELECT customer_id, customer_unique_id, zip_prefix, city, state
FROM `gold.dim_customer`
LIMIT 5;

-- Data BERMASKING 
SELECT * FROM `gold.v_customer_masked` LIMIT 5;