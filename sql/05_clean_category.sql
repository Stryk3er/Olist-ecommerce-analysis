-- 05_clean_category.sql
-- Vista de la capa clean para las categorías: columnas renombradas y sin la
-- fila del encabezado que se cargó como dato (ver 04_revision_category.sql).
-- Resultado esperado: 71 filas.

USE Olist;
GO

CREATE VIEW clean.category AS
SELECT column1 AS category_pt,
       column2 AS category_en
FROM raw.category
WHERE column1 NOT LIKE '%product_category_name%';
GO

-- Comprobación
SELECT * FROM clean.category;
