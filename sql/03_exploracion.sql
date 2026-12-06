-- 03_exploracion.sql
-- Exploración de raw antes de limpiar: grano de cada tabla, duplicados,
-- vacíos e inconsistencias. Los resultados están en docs/hallazgos.md.

USE Olist;
GO

-- ========== ORDERS ==========

-- ¿Hay order_id duplicados? (total vs distintos)
SELECT COUNT(*) AS total, COUNT(DISTINCT order_id) AS unicos
FROM raw.orders;

-- Pedidos por estado
SELECT order_status, COUNT(*) AS pedidos
FROM raw.orders
GROUP BY order_status
ORDER BY pedidos DESC;

-- Pedidos sin fecha de entrega al cliente
SELECT COUNT(*) AS pedidos_sin_entrega
FROM raw.orders
WHERE order_delivered_customer_date IS NULL
   OR order_delivered_customer_date = '';

-- Pedidos sin fecha de entrega, por estado
SELECT order_status, COUNT(*) AS pedidos_sin_entrega
FROM raw.orders
WHERE order_delivered_customer_date IS NULL
GROUP BY order_status
ORDER BY pedidos_sin_entrega DESC;

-- ========== ITEMS ==========

-- Grano: filas vs pedidos distintos
SELECT COUNT(*) AS total, COUNT(DISTINCT order_id) AS unicos
FROM raw.items;

-- Pedidos con más de un producto
SELECT order_id, COUNT(*) AS productos
FROM raw.items
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY productos DESC;

-- Detalle del pedido con más filas (21)
SELECT *
FROM raw.items
WHERE order_id = '8272b63d03f5f79c56e9e4120aec44ef';

-- Piezas por producto dentro de ese pedido
SELECT product_id, COUNT(*) AS productos
FROM raw.items
WHERE order_id = '8272b63d03f5f79c56e9e4120aec44ef'
GROUP BY product_id;

-- ========== PAYMENTS ==========

-- Grano: filas vs pedidos distintos
SELECT COUNT(*) AS total, COUNT(DISTINCT order_id) AS unicos
FROM raw.payments;

-- Pedidos con más de un pago
SELECT order_id, COUNT(*) AS pagos
FROM raw.payments
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY pagos DESC;

-- Detalle del pedido con más pagos (29)
SELECT *
FROM raw.payments
WHERE order_id = 'fa65dad1b0e818e3ccc5cb0e39231352';

-- Pagos con valor cero
SELECT *
FROM raw.payments
WHERE payment_value = '0.00'
ORDER BY payment_type;
