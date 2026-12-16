-- 15_model_fact_ventas.sql
-- Tabla de hechos de ventas para Power BI.
-- Grano: una fila por unidad vendida (cada fila de clean.items).
-- - JOIN con clean.orders por order_id para traer cliente, estado y fecha.
--   Se usa JOIN normal porque todas las filas de items encuentran su pedido y
--   order_id es único en orders: el conteo no cambia (112,650 antes y después).
-- - fecha: la fecha de compra sin hora (CAST a date), para relacionarla con el
--   calendario en Power BI.
-- - Unidades vendidas = conteo de filas; venta = suma de precio.
-- Resultado esperado: 112,650 filas.

USE Olist;
GO

-- Comprobación previa: el join no pierde ni multiplica filas (esperado 112,650)
SELECT COUNT(*) AS filas
FROM clean.items AS i
JOIN clean.orders AS o
    ON i.order_id = o.order_id;
GO

CREATE VIEW model.fact_ventas AS
SELECT i.order_id,
       i.item_num,
       i.product_id,
       i.seller_id,
       o.customer_id,
       o.order_status,
       o.fecha_compra,
       CAST(o.fecha_compra AS date) AS fecha,
       i.precio,
       i.flete
FROM clean.items AS i
JOIN clean.orders AS o
    ON i.order_id = o.order_id;
GO

-- Comprobación (esperado 112,650)
SELECT COUNT(*) AS filas FROM model.fact_ventas;
