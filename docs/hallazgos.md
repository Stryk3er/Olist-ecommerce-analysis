# Hallazgos de la exploración (capa raw)

Resultado de `sql/03_exploracion.sql`. Cada punto se atiende en la capa `clean`.

| # | Tabla | Hallazgo | Tipo |
|---|---|---|---|
| 1 | category | 72 filas en lugar de 71: el CSV inicia con un BOM, el asistente no detectó el encabezado, nombró las columnas column1/column2 y cargó el encabezado como dato. Se excluye en clean con `NOT LIKE` (ver `sql/04_revision_category.sql`) | Problema (resuelto en clean) |
| 2 | orders | 8 pedidos `delivered` sin fecha de entrega al cliente | Problema |
| 3 | orders | 6 pedidos `canceled` con fecha de entrega | Problema |
| 4 | orders | `order_id` sin duplicados (99,441 filas = 99,441 distintos) | OK |
| 5 | items | Una fila por unidad vendida; no hay columna de cantidad; precio y flete son por unidad | Grano |
| 6 | items | 775 pedidos de `orders` no tienen productos (98,666 pedidos distintos en items) | Problema |
| 7 | payments | Un pedido puede tener varios pagos; máximo 29 (todos voucher) | Grano |
| 8 | payments | 1 pedido de `orders` sin ningún pago (99,440 pedidos distintos en payments) | Problema |
| 9 | payments | 6 pagos voucher y 3 `not_defined` con valor 0.00 | Problema |
| 10 | todas | En `raw` los números y fechas están como texto: ordenar o comparar montos da resultados incorrectos | Por diseño, se corrige en clean |
| 11 | customers | Cada pedido genera su propio `customer_id` (99,441); la persona real se identifica con `customer_unique_id` (96,096 distintos) | Grano |
| 12 | customers | 23,995 códigos postales empiezan con cero: se conservan como texto para no perder el cero inicial | Decisión de tipo |
| 13 | sellers | `seller_city` capturado a mano: 6 variantes mal escritas de `sao paulo` (8 vendedores) unificadas con `CASE` en clean; tras la corrección, `sao paulo` queda con 702 vendedores | Problema (resuelto en clean) |
| 14 | sellers | Otras ciudades con errores (estado pegado como `maua/sao paulo`, un correo electrónico, un número): ~1% de las filas, no se corrigen; el análisis geográfico se hace por estado | Problema (documentado) |
| 15 | products | 610 productos sin categoría (`NULL`); en clean se muestran como `sin_categoria` con `ISNULL` | Problema (resuelto en clean) |
| 16 | products | Las columnas `product_name_lenght` y `product_description_lenght` traen "length" mal escrito en el dataset original; los alias de clean lo corrigen | Problema (resuelto en clean) |
| 17 | reviews | `review_id` no es único: 98,410 distintos en 99,224 filas; un mismo review_id aparece hasta en 3 pedidos con calificación, comentario y fechas idénticos. Es una encuesta asociada a varios pedidos, no un error: se conservan todas las filas | Grano |
| 18 | reviews | 768 pedidos de `orders` no tienen reseña (98,673 pedidos distintos en reviews) | Hallazgo |
| 19 | category | La tabla de traducción no incluye `pc_gamer` (3 productos) ni `portateis_cozinha_e_preparadores_de_alimentos` (10). En `model.dim_producto` se usa `LEFT JOIN` para no perderlos y se muestra el nombre en portugués | Problema (resuelto en model) |
| 20 | orders | 7,827 pedidos llegaron después de la fecha estimada (~8% de los entregados); en `model.fact_pedidos` se marcan con `a_tiempo = 0` | Hallazgo |
| 21 | orders | Los extremos del dataset están incompletos: 2016 tiene meses casi vacíos (noviembre sin ventas) y septiembre-octubre de 2018 casi no tienen pedidos. El dashboard usa solo enero 2017 – agosto 2018 | Decisión de análisis |
| 22 | ventas | Pico de ventas en noviembre de 2017, probablemente por Black Friday; en 2018 las ventas se estabilizan en torno a R$ 1 millón al mes | Hallazgo de negocio |
| 23 | entregas | En ene 2017 – ago 2018 llegó a tiempo el 91.9% de los pedidos entregados, con 12.5 días promedio. Los días de entrega suben a ~15 en nov-dic 2017 (tras Black Friday) y a ~17 en feb-mar 2018 | Hallazgo de negocio |
| 24 | entregas | La caída de los días de entrega a ~8 en jul-ago 2018 puede estar sesgada: los pedidos de esos meses que tardaban más quizá no se habían entregado al cortarse el dataset (datos censurados) | Advertencia |
| 25 | entregas | Los estados del noreste, como Alagoas (AL) y Maranhão (MA), tienen el menor % de entregas a tiempo (~75-80%) | Hallazgo de negocio |
| 26 | clientes | En ene 2017 – ago 2018 compraron 95,774 clientes únicos y solo 2,975 (3.1%) compraron más de una vez: casi todos los clientes compran una sola vez | Hallazgo de negocio |
| 27 | clientes | São Paulo concentra ~40 mil clientes, casi tanto como los otros nueve estados del top 10 juntos; los estados con peores entregas (noreste) no aparecen en el top | Hallazgo de negocio |

## Conteos de carga

| Tabla | Filas |
|---|---|
| category | 72 |
| customers | 99,441 |
| geolocation | 1,000,163 |
| items | 112,650 |
| orders | 99,441 |
| payments | 103,886 |
| products | 32,951 |
| reviews | 99,224 |
| sellers | 3,095 |

## Pedidos sin fecha de entrega, por estado (total 2,965)

| Estado | Pedidos |
|---|---|
| shipped | 1,107 |
| canceled | 619 |
| unavailable | 609 |
| invoiced | 314 |
| processing | 301 |
| delivered | 8 |
| created | 5 |
| approved | 2 |

## Implicaciones para el modelo

- `items` y `payments` no se pueden unir directamente por `order_id`: un pedido con 3 piezas y 2 pagos generaría 6 filas e inflaría las ventas.
- Unidades vendidas = conteo de filas de `items`.
