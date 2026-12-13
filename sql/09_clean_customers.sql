-- 09_clean_customers.sql
-- Vista de la capa clean para los clientes. No hay conversiones de tipo:
-- - customer_unique_id es un código alfanumérico.
-- - customer_zip_code_prefix se queda como texto: 23,995 códigos empiezan con
--   cero y lo perderían al convertirse a int, rompiendo el cruce con otras tablas.
-- Grano: cada pedido genera su propio customer_id (99,441). La persona real se
-- identifica con customer_unique_id (96,096 distintos).
-- Resultado esperado: 99,441 filas.

USE Olist;
GO

-- Exploración
SELECT COUNT(*) AS zipcodes_con_cero
FROM raw.customers
WHERE customer_zip_code_prefix LIKE '0%';

SELECT COUNT(*)                           AS total,
       COUNT(DISTINCT customer_id)        AS unicos,
       COUNT(DISTINCT customer_unique_id) AS clientes_reales
FROM raw.customers;
GO

CREATE VIEW clean.customers AS
SELECT customer_id,
       customer_unique_id       AS cliente_unico,
       customer_zip_code_prefix AS codigo_postal,
       customer_city            AS ciudad,
       customer_state           AS estado
FROM raw.customers;
GO

-- Comprobación (esperado 99,441)
SELECT COUNT(*) AS filas FROM clean.customers;
