-- 11_clean_products.sql
-- Vista de la capa clean para los productos.
-- - Siete columnas numéricas pasan a int (ninguna trae decimales). Antes se
--   comprobó que ningún valor no vacío se pierde en la conversión (0 en cada una).
-- - Los nombres originales "product_name_lenght" y "product_description_lenght"
--   traen un error de ortografía del dataset; los alias lo corrigen.
-- - 610 productos no tienen categoría (NULL); se muestran como 'sin_categoria'
--   para que en Power BI no aparezcan como "(En blanco)".
-- Resultado esperado: 32,951 filas.

USE Olist;
GO

-- Exploración: productos sin categoría (esperado 610)
SELECT COUNT(*) AS sin_categoria
FROM raw.products
WHERE product_category_name IS NULL
   OR product_category_name = '';

-- Validación: valores que no se pueden convertir a int (esperado 0 en cada columna)
SELECT COUNT(*) AS no_convertibles FROM raw.products
WHERE product_name_lenght IS NOT NULL AND TRY_CAST(product_name_lenght AS int) IS NULL;

SELECT COUNT(*) AS no_convertibles FROM raw.products
WHERE product_description_lenght IS NOT NULL AND TRY_CAST(product_description_lenght AS int) IS NULL;

SELECT COUNT(*) AS no_convertibles FROM raw.products
WHERE product_photos_qty IS NOT NULL AND TRY_CAST(product_photos_qty AS int) IS NULL;

SELECT COUNT(*) AS no_convertibles FROM raw.products
WHERE product_weight_g IS NOT NULL AND TRY_CAST(product_weight_g AS int) IS NULL;

SELECT COUNT(*) AS no_convertibles FROM raw.products
WHERE product_length_cm IS NOT NULL AND TRY_CAST(product_length_cm AS int) IS NULL;

SELECT COUNT(*) AS no_convertibles FROM raw.products
WHERE product_height_cm IS NOT NULL AND TRY_CAST(product_height_cm AS int) IS NULL;

SELECT COUNT(*) AS no_convertibles FROM raw.products
WHERE product_width_cm IS NOT NULL AND TRY_CAST(product_width_cm AS int) IS NULL;
GO

CREATE VIEW clean.products AS
SELECT product_id,
       ISNULL(product_category_name, 'sin_categoria')  AS categoria,
       TRY_CAST(product_name_lenght        AS int)     AS largo_nombre,
       TRY_CAST(product_description_lenght AS int)     AS largo_descripcion,
       TRY_CAST(product_photos_qty         AS int)     AS num_fotos,
       TRY_CAST(product_weight_g           AS int)     AS peso_g,
       TRY_CAST(product_length_cm          AS int)     AS largo_cm,
       TRY_CAST(product_height_cm          AS int)     AS alto_cm,
       TRY_CAST(product_width_cm           AS int)     AS ancho_cm
FROM raw.products;
GO

-- Comprobación (esperado 32,951)
SELECT COUNT(*) AS filas FROM clean.products;
