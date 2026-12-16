-- 16_model_fact_pedidos.sql
-- Tabla de hechos de pedidos para Power BI (entregas y clientes).
-- Grano: una fila por pedido. No necesita join: todo viene de clean.orders;
-- la relación con dim_cliente se hace en Power BI por customer_id.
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

CREATE VIEW model.fact_pedidos AS
SELECT order_id,
       customer_id,
       order_status,
       fecha_compra,
       CAST(fecha_compra AS date) AS fecha,
       fecha_entrega_cliente,
       fecha_entrega_estimada,
       DATEDIFF(day, fecha_compra, fecha_entrega_cliente) AS dias_entrega,
       CASE
           WHEN fecha_entrega_cliente IS NULL THEN NULL
           WHEN fecha_entrega_cliente <= fecha_entrega_estimada THEN 1
           ELSE 0
       END AS a_tiempo
FROM clean.orders;
GO

-- Comprobación (esperado 99,441)
SELECT COUNT(*) AS filas FROM model.fact_pedidos;
