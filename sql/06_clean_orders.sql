-- 06_clean_orders.sql
-- Vista de la capa clean para los pedidos: las cinco columnas de fecha pasan
-- de texto a datetime2(0) con TRY_CAST. Antes de crearla se comprobó, columna
-- por columna, que ninguna fecha no vacía se convierte en NULL (resultado: 0).
-- Los NULL que quedan son pedidos sin esa etapa (por ejemplo, sin entregar).
-- Resultado esperado: 99,441 filas.

USE Olist;
GO

-- Validación: fechas que no se pueden convertir (esperado 0 en cada columna)
SELECT COUNT(*) AS no_convertibles FROM raw.orders
WHERE order_purchase_timestamp IS NOT NULL
  AND TRY_CAST(order_purchase_timestamp AS datetime2(0)) IS NULL;

SELECT COUNT(*) AS no_convertibles FROM raw.orders
WHERE order_approved_at IS NOT NULL
  AND TRY_CAST(order_approved_at AS datetime2(0)) IS NULL;

SELECT COUNT(*) AS no_convertibles FROM raw.orders
WHERE order_delivered_carrier_date IS NOT NULL
  AND TRY_CAST(order_delivered_carrier_date AS datetime2(0)) IS NULL;

SELECT COUNT(*) AS no_convertibles FROM raw.orders
WHERE order_delivered_customer_date IS NOT NULL
  AND TRY_CAST(order_delivered_customer_date AS datetime2(0)) IS NULL;

SELECT COUNT(*) AS no_convertibles FROM raw.orders
WHERE order_estimated_delivery_date IS NOT NULL
  AND TRY_CAST(order_estimated_delivery_date AS datetime2(0)) IS NULL;
GO

CREATE VIEW clean.orders AS
SELECT order_id,
       customer_id,
       order_status,
       TRY_CAST(order_purchase_timestamp      AS datetime2(0)) AS fecha_compra,
       TRY_CAST(order_approved_at             AS datetime2(0)) AS fecha_aprobacion,
       TRY_CAST(order_delivered_carrier_date  AS datetime2(0)) AS fecha_entrega_paqueteria,
       TRY_CAST(order_delivered_customer_date AS datetime2(0)) AS fecha_entrega_cliente,
       TRY_CAST(order_estimated_delivery_date AS datetime2(0)) AS fecha_entrega_estimada
FROM raw.orders;
GO

-- Comprobación (esperado 99,441)
SELECT COUNT(*) AS filas FROM clean.orders;
