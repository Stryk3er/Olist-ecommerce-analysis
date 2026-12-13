-- 12_clean_reviews.sql
-- Vista de la capa clean para las reseñas.
-- Conversiones: review_score a int; review_creation_date y
-- review_answer_timestamp a datetime2(0). Antes se comprobó que ningún valor no
-- vacío se pierde en la conversión (0 en cada columna).
-- Grano: una fila por combinación de reseña y pedido. Un mismo review_id puede
-- aparecer hasta en 3 pedidos (99,224 filas, 98,410 review_id distintos,
-- 98,673 order_id distintos): es una sola encuesta asociada a varios pedidos,
-- no un error, así que no se eliminan filas.
-- Resultado esperado: 99,224 filas.

USE Olist;
GO

-- Validación: valores que no se pueden convertir (esperado 0 en cada columna)
SELECT COUNT(*) AS no_convertibles FROM raw.reviews
WHERE review_score IS NOT NULL AND TRY_CAST(review_score AS int) IS NULL;

SELECT COUNT(*) AS no_convertibles FROM raw.reviews
WHERE review_creation_date IS NOT NULL AND TRY_CAST(review_creation_date AS datetime2(0)) IS NULL;

SELECT COUNT(*) AS no_convertibles FROM raw.reviews
WHERE review_answer_timestamp IS NOT NULL AND TRY_CAST(review_answer_timestamp AS datetime2(0)) IS NULL;

-- Exploración: grano de la tabla
SELECT COUNT(*)                  AS total,
       COUNT(DISTINCT review_id) AS reviews_unicos,
       COUNT(DISTINCT order_id)  AS pedidos_unicos
FROM raw.reviews;

-- review_id repetidos (máximo 3)
SELECT review_id, COUNT(*) AS repeticiones
FROM raw.reviews
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY repeticiones DESC;

-- Detalle de un review_id repetido: solo cambia order_id
SELECT *
FROM raw.reviews
WHERE review_id = '69a1068c3128a14994e3e422e4539e04';
GO

CREATE VIEW clean.reviews AS
SELECT review_id,
       order_id,
       TRY_CAST(review_score            AS int)          AS calificacion,
       review_comment_title                              AS titulo_comentario,
       review_comment_message                            AS comentario,
       TRY_CAST(review_creation_date    AS datetime2(0)) AS fecha_encuesta,
       TRY_CAST(review_answer_timestamp AS datetime2(0)) AS fecha_respuesta
FROM raw.reviews;
GO

-- Comprobación (esperado 99,224)
SELECT COUNT(*) AS filas FROM clean.reviews;
