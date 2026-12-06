-- 02_validar_carga.sql
-- Cuenta las filas de cada tabla de raw para validar la importación de los CSV.

USE Olist;
GO

SELECT 'category'    AS tabla, COUNT(*) AS resultados FROM raw.category
UNION ALL
SELECT 'customers',   COUNT(*) FROM raw.customers
UNION ALL
SELECT 'geolocation', COUNT(*) FROM raw.geolocation
UNION ALL
SELECT 'items',       COUNT(*) FROM raw.items
UNION ALL
SELECT 'orders',      COUNT(*) FROM raw.orders
UNION ALL
SELECT 'payments',    COUNT(*) FROM raw.payments
UNION ALL
SELECT 'products',    COUNT(*) FROM raw.products
UNION ALL
SELECT 'reviews',     COUNT(*) FROM raw.reviews
UNION ALL
SELECT 'sellers',     COUNT(*) FROM raw.sellers;
