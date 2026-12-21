# Análisis de e-commerce Olist: de SQL a Power BI

Proyecto personal de análisis de datos de punta a punta: carga de datos crudos a SQL Server, limpieza y modelado en capas con SQL, y dashboard en Power BI con medidas DAX.

## Dataset

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle): alrededor de 100 mil pedidos de 2016 a 2018, en 9 tablas (pedidos, productos por pedido, pagos, reseñas, clientes, vendedores, productos, categorías y geolocalización).

Los CSV no se incluyen en el repositorio. Para reproducir el proyecto, descárgalos de Kaggle y colócalos en la carpeta `Datos/`.

## Herramientas

- SQL Server Developer + SQL Server Management Studio (SSMS)
- Power BI Desktop (Power Query y DAX)

## Arquitectura

La base `Olist` se organiza en tres esquemas:

| Capa | Contenido |
|---|---|
| `raw` | Los 9 CSV cargados tal cual, todas las columnas como texto |
| `clean` | Tipos de dato correctos, vacíos normalizados e inconsistencias resueltas |
| `model` | Tablas de hechos y dimensiones (modelo estrella) que consume Power BI |

## Estructura del repositorio

```
├── sql/        Scripts numerados en orden de ejecución
├── docs/       Hallazgos, decisiones de limpieza y dudas frecuentes de SQL
├── powerbi/    Archivo .pbix del dashboard
└── Datos/      CSV de Kaggle (no versionados)
```

## Cómo reproducirlo

1. Ejecuta `sql/01_crear_base.sql` para crear la base y los esquemas.
2. Importa cada CSV al esquema `raw` con el asistente **Importar archivo plano** de SSMS, con todas las columnas como `nvarchar`.
3. Ejecuta `sql/02_validar_carga.sql` y compara los conteos con `docs/hallazgos.md`.
4. Ejecuta `sql/03_exploracion.sql` para reproducir la exploración.

## Avance

- [x] Base de datos y capas
- [x] Carga de los 9 CSV a `raw` y validación de conteos
- [x] Exploración de `orders`, `items` y `payments` ([hallazgos](docs/hallazgos.md))
- [x] Limpieza en `clean`: 8 vistas (`geolocation` queda pendiente, solo se usará si hay análisis en mapa)
- [x] Modelo estrella: 4 vistas en `model` (`fact_ventas`, `fact_pedidos`, `dim_producto`, `dim_clientes`) y `dim_fecha` generada en Power Query, relacionadas en Power BI
- [x] Dashboard en Power BI: 3 páginas (Ventas, Entregas, Clientes), 9 medidas DAX validadas contra SQL, tema oscuro con colores de Olist
- [ ] Conclusiones y capturas del dashboard en el README
