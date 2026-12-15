-- 13_model_dim_producto.sql
-- Dimensión de productos para Power BI: cada producto con su categoría en
-- portugués y en inglés, más sus medidas.
-- - Se usa LEFT JOIN: con un JOIN normal (inner) se perdían 623 productos
--   (32,328 en lugar de 32,951) que no encuentran traducción:
--     sin_categoria (610), portateis_cozinha_e_preparadores_de_alimentos (10)
--     y pc_gamer (3).
-- - Si no hay traducción, categoria_en toma el nombre en portugués (ISNULL).
-- Resultado esperado: 32,951 filas.

USE Olist;
GO

-- Exploración: productos sin traducción de categoría
SELECT p.categoria, COUNT(*) AS productos
FROM clean.products AS p
LEFT JOIN clean.category AS c
    ON p.categoria = c.category_pt
WHERE c.category_en IS NULL
GROUP BY p.categoria;
GO

CREATE VIEW model.dim_producto AS
SELECT p.product_id,
       p.categoria                         AS categoria_pt,
       ISNULL(c.category_en, p.categoria)  AS categoria_en,
       p.peso_g,
       p.largo_cm,
       p.alto_cm,
       p.ancho_cm
FROM clean.products AS p
LEFT JOIN clean.category AS c
    ON p.categoria = c.category_pt;
GO

-- Comprobación (esperado 32,951)
SELECT COUNT(*) AS filas FROM model.dim_producto;
