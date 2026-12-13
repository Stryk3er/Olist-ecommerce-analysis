-- 04_revision_category.sql
-- raw.category tiene 72 filas, pero el CSV trae 71 categorías.
-- Causa: el archivo inicia con un BOM (carácter invisible de UTF-8), el asistente
-- de importación no reconoció la primera línea como encabezado, nombró las
-- columnas column1/column2 y cargó el encabezado como una fila de datos.
-- Solución: dejar raw intacta y, al pasar a clean, renombrar columnas y excluir
-- esa fila. Se usa LIKE con % porque el BOM impide la comparación exacta con =.

USE Olist;
GO

-- Columnas renombradas y sin la fila del encabezado (resultado esperado: 71 filas)
SELECT column1 AS category_pt,
       column2 AS category_en
FROM raw.category
WHERE column1 NOT LIKE '%product_category_name%';
