--Jumlah baris per tabel di database bronze
SELECT 'orders' AS tabel, COUNT(*) AS baris FROM `bronze.orders`
UNION ALL SELECT 'order_items', COUNT(*) FROM `bronze.order_items`
UNION ALL SELECT 'customers', COUNT(*) FROM `bronze.customers`
UNION ALL SELECT 'products', COUNT(*) FROM `bronze.products`
UNION ALL SELECT 'sellers', COUNT(*) FROM `bronze.sellers`
UNION ALL SELECT 'order_reviews', COUNT(*) FROM `bronze.order_reviews`
UNION ALL SELECT 'category_translation', COUNT(*) FROM `bronze.category_translation`;

--Daftar kolom dan tipe data seluruh tabel bronze
SELECT table_name, column_name, data_type
FROM bronze.INFORMATION_SCHEMA.COLUMNS
ORDER BY table_name, ordinal_position;