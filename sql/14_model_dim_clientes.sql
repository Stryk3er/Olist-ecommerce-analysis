-- 14_model_dim_clientes.sql
-- Dimensión de clientes para Power BI.
-- - Llave: customer_id, la columna que comparte con clean.orders.
-- - Cada pedido genera su propio customer_id, así que para contar personas
--   reales se usa cliente_unico (customer_unique_id).
-- - No necesita join: todo viene de clean.customers.
-- Resultado esperado: 99,441 filas.

USE Olist;
GO

CREATE VIEW model.dim_clientes AS
SELECT customer_id,
       cliente_unico,
       codigo_postal,
       ciudad,
       estado
FROM clean.customers;
GO

-- Comprobación (esperado 99,441)
SELECT COUNT(*) AS filas FROM model.dim_clientes;
