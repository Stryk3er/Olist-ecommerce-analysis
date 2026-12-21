-- 16_model_fact_pedidos.sql
-- Tabla de hechos de pedidos para Power BI (entregas y clientes).
-- Grano: una fila por pedido. JOIN con clean.customers solo para traer
-- cliente_unico; la relación con dim_clientes se hace en Power BI por customer_id.
-- - dias_entrega: días entre compra y entrega al cliente (DATEDIFF). Es NULL
--   si el pedido no se entregó; no se inventan valores.
-- - a_tiempo: 1 si llegó en o antes de la fecha estimada, 0 si llegó tarde,
--   NULL si no se entregó. 7,827 pedidos llegaron tarde (~8% de los entregados).
-- Resultado esperado: 99,441 filas.

USE Olist;
GO

-- Comprobación: pedidos que llegaron tarde (esperado > 0; resultado 7,827)
SELECT COUNT(*) AS pedidos_tarde
FROM clean.orders
WHERE fecha_entrega_cliente > fecha_entrega_estimada;
GO

-- Versión 2: se agrega cliente_unico con un JOIN a clean.customers, para que
-- la medida de clientes cuente sobre una sola tabla (la versión anterior usaba
-- CALCULATE con fact_pedidos como filtro y trababa Power BI).
CREATE OR ALTER VIEW model.fact_pedidos AS
SELECT o.order_id,
       o.customer_id,
       c.cliente_unico,
       o.order_status,
       o.fecha_compra,
       CAST(o.fecha_compra AS date) AS fecha,
       o.fecha_entrega_cliente,
       o.fecha_entrega_estimada,
       DATEDIFF(day, o.fecha_compra, o.fecha_entrega_cliente) AS dias_entrega,
       CASE
           WHEN o.fecha_entrega_cliente IS NULL THEN NULL
           WHEN o.fecha_entrega_cliente <= o.fecha_entrega_estimada THEN 1
           ELSE 0
       END AS a_tiempo
FROM clean.orders AS o
JOIN clean.customers AS c
    ON o.customer_id = c.customer_id;
GO

-- Comprobación (esperado 99,441)
SELECT COUNT(*) AS filas FROM model.fact_pedidos;
