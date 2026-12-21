# Análisis de e-commerce Olist: de SQL a Power BI

Proyecto personal de análisis de datos de punta a punta: carga de datos crudos a SQL Server, limpieza y modelado en capas con SQL, y un dashboard en Power BI con medidas DAX para responder tres preguntas de negocio.

> Proyecto personal con datos públicos. No está afiliado a Olist.

## Preguntas de negocio

El dashboard está pensado para lo que revisaría un director comercial:

1. **Ventas:** ¿cuánto se vende, cómo evoluciona mes a mes y qué categorías venden más?
2. **Entregas:** ¿cuánto tardan los pedidos, cuántos llegan a tiempo y dónde se falla?
3. **Clientes:** ¿cuántos clientes hay, dónde están y cuántos vuelven a comprar?

## Hallazgos principales

Periodo analizado: **enero 2017 – agosto 2018**. Los extremos del dataset (2016 y septiembre-octubre de 2018) están incompletos y se excluyeron para no distorsionar las tendencias.

- **R$ 13.54 millones en ventas** en 99.1 mil pedidos, con un ticket promedio de **R$ 137.68**.
- Las ventas **crecieron con fuerza durante 2017** y se **estabilizaron en torno a R$ 1 millón al mes** en 2018. El pico de **noviembre de 2017** coincide con Black Friday.
- **91.9% de los pedidos llegó a tiempo**, con **12.5 días** promedio de entrega. Los días de entrega suben a ~15 justo después del pico de Black Friday y a ~17 en febrero-marzo de 2018.
- Los estados del **noreste**, como Alagoas (AL) y Maranhão (MA), tienen el peor cumplimiento (~75-80% a tiempo). Ninguno aparece entre los 10 estados con más clientes: el negocio se concentra en el sureste.
- **São Paulo** concentra ~40 mil clientes, casi tanto como los otros nueve estados del top 10 juntos.
- **Solo el 3.1% de los clientes compró más de una vez** (2,975 de 95,774). Casi todo el crecimiento viene de clientes nuevos: la retención es la mayor oportunidad.

Advertencia: la mejora en días de entrega de mediados de 2018 puede estar sobrestimada, porque los pedidos lentos de esos meses quizá no se habían entregado cuando se cortó el dataset (datos censurados).

## Dashboard

### Ventas
![Página Ventas](docs/img/Ventas.png)

### Entregas
![Página Entregas](docs/img/Entregas.png)

### Clientes
![Página Clientes](docs/img/Clientes.png)

## Cómo lo construí

### Arquitectura en capas

La base `Olist` en SQL Server se organiza en tres esquemas, y Power BI solo lee la última:

| Capa | Contenido |
|---|---|
| `raw` | Los 9 CSV cargados tal cual, todas las columnas como texto |
| `clean` | 8 vistas con tipos correctos, nombres en español y datos corregidos |
| `model` | Modelo estrella: `fact_ventas`, `fact_pedidos`, `dim_producto`, `dim_clientes` |

El calendario (`dim_fecha`) se genera en Power Query a partir de la primera y la última fecha de compra.

### Modelo estrella

- **`fact_ventas`**: una fila por unidad vendida (Olist no tiene columna de cantidad).
- **`fact_pedidos`**: una fila por pedido, con días de entrega y si llegó a tiempo.
- **Dimensiones:** producto (con la categoría traducida al inglés), cliente y fecha.
- Relaciones en una sola dirección, de cada dimensión a las tablas de hechos. Las tablas de hechos no se relacionan entre sí para evitar caminos ambiguos.

### Decisiones clave

- **Todo se carga como texto en `raw`** y los tipos se convierten en `clean` con `TRY_CAST`, comprobando columna por columna que ningún valor se pierda.
- **Los códigos postales se quedan como texto**: 23,995 empiezan con cero y lo perderían como número.
- **Las ciudades mal capturadas** de vendedores (6 variantes de "sao paulo") se unifican con `CASE`.
- **`LEFT JOIN` para las categorías**: con un `JOIN` normal se perdían 623 productos sin traducción.
- **`items` y `payments` no se unen directamente**: un pedido con varias piezas y varios pagos multiplicaría las ventas.
- **Los cálculos pesados van en SQL**: agregar `cliente_unico` a `fact_pedidos` hizo que las medidas de clientes dejaran de trabar Power BI.
- **Cada medida DAX se validó contra una consulta en SQL.**

El detalle de los 27 hallazgos y decisiones está en [`docs/hallazgos.md`](docs/hallazgos.md).

### Medidas DAX

`Venta total`, `Pedidos`, `Ticket promedio`, `% a tiempo`, `Días promedio entrega`, `Clientes unicos`, `Clientes recurrentes` y `% clientes recurrentes`. Las fórmulas están en [`docs/dudas-frecuentes-sql.md`](docs/dudas-frecuentes-sql.md#12-medidas-dax).

## Herramientas

- SQL Server Express + SQL Server Management Studio (SSMS)
- Power BI Desktop (Power Query, modelo de datos y DAX)
- Git y GitHub

## Estructura del repositorio

```
├── sql/        Scripts numerados en orden de ejecución (01 a 16)
├── docs/       Hallazgos, dudas frecuentes de SQL y capturas
├── powerbi/    Dashboard (.pbix) y tema de colores (.json)
└── Datos/      CSV de Kaggle (no versionados)
```

## Cómo reproducirlo

1. Descarga el [dataset de Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) y coloca los CSV en `Datos/`.
2. Ejecuta `sql/01_crear_base.sql` para crear la base y los esquemas.
3. Importa cada CSV al esquema `raw` con **Importar archivo plano** de SSMS, con todas las columnas como `nvarchar`.
4. Ejecuta `sql/02_validar_carga.sql` y compara los conteos con `docs/hallazgos.md`.
5. Ejecuta en orden los scripts `03` a `16` para la exploración, las vistas de `clean` y las de `model`.
6. Abre `powerbi/olist_dashboard.pbix`, ajusta el servidor si es necesario y da **Actualizar**.

## Lo que aprendí

Este fue mi primer proyecto de datos de punta a punta. Documenté mis errores y dudas mientras lo construía en [`docs/dudas-frecuentes-sql.md`](docs/dudas-frecuentes-sql.md), por si le sirven a alguien que esté aprendiendo.

---

Julian Eduardo Martínez Navarro · [GitHub](https://github.com/Stryk3er) · [Blog](https://itadminmx.hashnode.dev)
