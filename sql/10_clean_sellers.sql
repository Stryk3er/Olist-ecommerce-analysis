-- 10_clean_sellers.sql
-- Vista de la capa clean para los vendedores. No hay conversiones de tipo
-- (seller_id es alfanumérico; el código postal se queda como texto).
-- seller_city se capturó a mano y tiene errores (611 valores distintos):
-- - 6 variantes mal escritas de "sao paulo" (8 vendedores) se unifican con CASE.
-- - El resto (ciudad con estado pegado, un correo, un número) afecta a ~1% de
--   las filas; se documenta y el análisis geográfico se hace por estado.
-- Resultado esperado: 3,095 filas.

USE Olist;
GO

-- Exploración: variantes de "paulo" antes y después de unificar
SELECT
    CASE WHEN seller_city IN ('são paulo', 'sao  paulo', 'sao paulop', 'sao paulo sp', 'sao paulo - sp', 'sao paulo / sao paulo')
         THEN 'sao paulo' ELSE seller_city END AS ciudad,
    COUNT(*) AS vendedores
FROM raw.sellers
WHERE seller_city LIKE '%paulo%'
GROUP BY
    CASE WHEN seller_city IN ('são paulo', 'sao  paulo', 'sao paulop', 'sao paulo sp', 'sao paulo - sp', 'sao paulo / sao paulo')
         THEN 'sao paulo' ELSE seller_city END
ORDER BY ciudad;
GO

CREATE VIEW clean.sellers AS
SELECT seller_id,
       seller_zip_code_prefix AS codigo_postal,
       CASE WHEN seller_city IN ('são paulo', 'sao  paulo', 'sao paulop', 'sao paulo sp', 'sao paulo - sp', 'sao paulo / sao paulo')
            THEN 'sao paulo' ELSE seller_city END AS ciudad,
       seller_state AS estado
FROM raw.sellers;
GO

-- Comprobación (esperado 3,095)
SELECT COUNT(*) AS filas FROM clean.sellers;
