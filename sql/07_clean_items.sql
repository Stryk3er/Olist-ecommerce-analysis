-- 07_clean_items.sql
-- Vista de la capa clean para los productos de cada pedido.
-- Grano: una fila por unidad vendida (no hay columna de cantidad).
-- Conversiones: order_item_id a int, shipping_limit_date a datetime2(0),
-- price y freight_value a decimal(10,2). Antes se comprobó que ningún valor
-- no vacío se pierde en la conversión (resultado: 0 en cada columna).
-- Resultado esperado: 112,650 filas.

USE Olist;
GO

-- Validación: valores que no se pueden convertir (esperado 0 en cada columna)
SELECT COUNT(*) AS no_convertibles FROM raw.items
WHERE order_item_id IS NOT NULL
  AND TRY_CAST(order_item_id AS int) IS NULL;

SELECT COUNT(*) AS no_convertibles FROM raw.items
WHERE shipping_limit_date IS NOT NULL
  AND TRY_CAST(shipping_limit_date AS datetime2(0)) IS NULL;

SELECT COUNT(*) AS no_convertibles FROM raw.items
WHERE price IS NOT NULL
  AND TRY_CAST(price AS decimal(10,2)) IS NULL;

SELECT COUNT(*) AS no_convertibles FROM raw.items
WHERE freight_value IS NOT NULL
  AND TRY_CAST(freight_value AS decimal(10,2)) IS NULL;
GO

CREATE VIEW clean.items AS
SELECT order_id,
       TRY_CAST(order_item_id       AS int)           AS item_num,
       product_id,
       seller_id,
       TRY_CAST(shipping_limit_date AS datetime2(0))  AS fecha_limite_envio,
       TRY_CAST(price               AS decimal(10,2)) AS precio,
       TRY_CAST(freight_value       AS decimal(10,2)) AS flete
FROM raw.items;
GO

-- Comprobación (esperado 112,650)
SELECT COUNT(*) AS filas FROM clean.items;
