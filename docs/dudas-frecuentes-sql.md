# Dudas frecuentes de SQL

Errores y dudas reales que tuve mientras construía este proyecto, con la explicación que me ayudó a entenderlos. Los ejemplos usan las tablas de Olist en SQL Server.

---

## 1. Estructura de una consulta

### El orden de escritura no es el orden de ejecución

Se **escribe** así:

```
SELECT → FROM → WHERE → GROUP BY → HAVING → ORDER BY
```

Pero SQL Server lo **ejecuta** así:

```
FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY
```

Consecuencia: un alias creado en el `SELECT` **no existe** todavía en `WHERE`, `GROUP BY` ni `HAVING`, pero **sí** en `ORDER BY`.

```sql
-- Mal: el alias no existe en HAVING
SELECT order_id, COUNT(*) AS productos
FROM raw.items
GROUP BY order_id
HAVING productos > 1;

-- Bien: se repite la función completa en HAVING; en ORDER BY sí sirve el alias
SELECT order_id, COUNT(*) AS productos
FROM raw.items
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY productos DESC;
```

### Olvidar el FROM

Si la lista de columnas es larga, es fácil olvidar el `FROM`. El síntoma es el error **"Nombre de columna no válido"** en todas las columnas: SQL Server no sabe de qué tabla leerlas.

### GO separa bloques

`CREATE SCHEMA` y `CREATE VIEW` deben ser lo único en su bloque. Si van después de otras instrucciones en el mismo script, se separan con `GO`.

```sql
CREATE DATABASE Olist;
GO
USE Olist;
GO
CREATE SCHEMA raw;
GO
```

### El punto y coma termina la instrucción

No puede ir antes de un `UNION ALL`, porque corta la consulta. Con varias consultas unidas, va **un solo** `;` al final.

---

## 2. Columnas y alias

### El alias va fuera del paréntesis

```sql
COUNT(* AS total)   -- Mal
COUNT(*) AS total   -- Bien
```

### Comillas simples solo para texto fijo

| Escrito | Qué entiende SQL Server |
|---|---|
| `'delivered'` | El texto delivered |
| `"delivered"` | Una **columna** llamada delivered (error) |
| `ORDER BY 'pedidos'` | Ordenar por un texto fijo (error) |
| `ORDER BY pedidos` | Ordenar por el alias pedidos |

Regla: comillas simples para texto; columnas y alias van **sin** comillas.

### Texto fijo como columna

Sirve para etiquetar resultados, por ejemplo al apilar conteos de varias tablas:

```sql
SELECT 'orders' AS tabla, COUNT(*) AS filas FROM raw.orders
UNION ALL
SELECT 'items', COUNT(*) FROM raw.items;
```

`UNION ALL` apila filas de consultas con la **misma cantidad de columnas, en el mismo orden**. Los nombres de las columnas salen de la primera consulta.

---

## 3. FROM con varias tablas

Separar tablas con comas en el `FROM` **no** las cuenta por separado: las combina todas contra todas (producto cartesiano). La sintaxis es válida, así que SQL Server no avisa; el error es de lógica.

```sql
-- Mal: multiplica las filas de las dos tablas
SELECT COUNT(*) FROM raw.category, raw.customers;
```

Para contar cada tabla, se escribe una consulta por tabla y se apilan con `UNION ALL`.

---

## 4. Contar y agrupar

### "¿Cuántos hay?" contra "¿cómo son?"

- `COUNT(*)` responde **¿cuántos hay?**: resume las filas en un número.
- `SELECT *` con `WHERE` y sin `GROUP BY` responde **¿cómo son?**: muestra cada fila completa.

```sql
-- ¿Cuántos pagos tiene este pedido?
SELECT COUNT(*) FROM raw.payments WHERE order_id = 'fa65dad1b0e818e3ccc5cb0e39231352';

-- ¿Cómo son esos pagos?
SELECT * FROM raw.payments WHERE order_id = 'fa65dad1b0e818e3ccc5cb0e39231352';
```

### Columna normal + COUNT necesita GROUP BY

Si en el `SELECT` hay una columna normal **y** una función como `COUNT`, esa columna debe estar en el `GROUP BY`. Si solo hay funciones, no hace falta.

```sql
-- Error: ¿qué order_id pondría junto a un solo total?
SELECT order_id, COUNT(*) FROM raw.payments;
```

### COUNT(DISTINCT) dentro de su propio grupo siempre da 1

```sql
-- Siempre 1: cada grupo tiene un solo estado
SELECT order_status, COUNT(DISTINCT order_status) FROM raw.orders GROUP BY order_status;

-- Bien: cuenta las filas de cada grupo
SELECT order_status, COUNT(*) FROM raw.orders GROUP BY order_status;
```

### Total contra distintos

Comparar `COUNT(*)` con `COUNT(DISTINCT col)` en la misma consulta revela duplicados y el **grano** de la tabla (qué representa una fila).

```sql
SELECT COUNT(*) AS total, COUNT(DISTINCT order_id) AS unicos FROM raw.items;
```

Si `total` es mayor que `unicos`, hay valores repetidos. No siempre es un error: en `items` un pedido tiene varias filas porque cada fila es una pieza vendida.

### Una consulta o varias

- **Una consulta:** cuando los conteos solo cambian dentro del `COUNT` y usan las mismas filas.
- **Una por columna:** cuando cada conteo necesita su propio `WHERE`.

---

## 5. Filtrar

### WHERE contra HAVING

- `WHERE` filtra **filas** antes de agrupar.
- `HAVING` filtra **grupos** después de agrupar.

### Una condición por columna

En un `WHERE` no se listan columnas separadas por comas. Cada condición lleva su columna, y se unen con `AND` u `OR`.

```sql
-- Mal
WHERE column1, column2 NOT LIKE '%x%'

-- Bien
WHERE column1 NOT LIKE '%x%'
```

### Vacío puede ser NULL o texto vacío

`NULL` no se compara con `=`, se usa `IS NULL`. Y un vacío también puede venir como texto vacío `''`, con las comillas pegadas, sin espacio.

```sql
WHERE order_delivered_customer_date IS NULL
   OR order_delivered_customer_date = ''
```

`' '` (con espacio) busca un texto que sea exactamente un espacio, no un vacío.

### LIKE y comodines

| Patrón | Encuentra |
|---|---|
| `'0%'` | Lo que **empieza** con 0 |
| `'%saude'` | Lo que **termina** con saude |
| `'%paulo%'` | Lo que **contiene** paulo |
| `'_ato'` | Un carácter cualquiera + ato (gato, pato) |

`NOT LIKE` invierte el filtro. Útil cuando `=` falla por caracteres invisibles, como el BOM que traía un CSV.

---

## 6. Tipos de dato

### Que se vea como número o fecha no significa que lo sea

Al importar todo como texto, `'2017-10-02'` es texto. Consecuencias:

- No se pueden restar fechas.
- Los números se ordenan **alfabéticamente**: `100.00` queda antes que `2.00`.

### TRY_CAST

Cambia el tipo de un valor. Si no puede convertirlo, devuelve `NULL` en esa fila en lugar de detener la consulta (como haría `CAST`).

```sql
TRY_CAST(order_purchase_timestamp AS datetime2(0))
TRY_CAST(price AS decimal(10,2))
TRY_CAST(order_item_id AS int)
```

`TRY_CAST` **no inventa valores**: un `NULL` sigue siendo `NULL`. Antes de usarlo conviene comprobar que no se pierde nada:

```sql
SELECT COUNT(*) FROM raw.items
WHERE price IS NOT NULL
  AND TRY_CAST(price AS decimal(10,2)) IS NULL;  -- esperado: 0
```

### Los ceros de datetime2

`datetime2` guarda hasta 7 decimales de segundo y rellena con ceros. `datetime2(0)` guarda solo hasta los segundos.

### Solo dígitos no significa número

Si no vas a hacer cuentas con un valor, se queda como texto: códigos postales, teléfonos, IDs. En Olist, 23,995 códigos postales empiezan con cero; convertidos a `int` perderían el cero y ya no coincidirían con otras tablas.

### Dinero: decimal(10,2)

Hasta 10 dígitos en total, 2 después del punto. Es exacto con centavos.

---

## 7. Limpiar valores

### ISNULL

Reemplaza un `NULL` por el valor que le digas:

```sql
ISNULL(product_category_name, 'sin_categoria') AS categoria
```

### CASE

Un "si... entonces..." por fila. Con `IN` compara contra una lista:

```sql
CASE
    WHEN seller_city IN ('são paulo', 'sao paulop') THEN 'sao paulo'
    ELSE seller_city
END AS ciudad
```

Después de `CASE` va directo el `WHEN`, y termina con `END`. Si agrupas por un `CASE`, en el `GROUP BY` se repite **completo**, sin el alias.

---

## 8. Vistas

Una vista guarda una consulta dentro de la base con nombre propio, para usarla como si fuera una tabla.

```sql
CREATE VIEW clean.category AS
SELECT column1 AS category_pt, column2 AS category_en
FROM raw.category
WHERE column1 NOT LIKE '%product_category_name%';
```

Al crearla no muestra filas, solo "Los comandos se han completado correctamente". Se comprueba consultándola. Antes de crearla, conviene probar el `SELECT` con `TOP 10` y quitar el `TOP` al final.

---

## 9. Joins

### Estructura

Un `JOIN` pone lado a lado las columnas de dos tablas, emparejando las filas donde una columna coincide. Es parecido a `BUSCARV` en Excel.

```sql
SELECT p.product_id, p.categoria, c.category_en
FROM clean.products AS p
JOIN clean.category AS c
    ON p.categoria = c.category_pt;
```

| Parte | Qué hace |
|---|---|
| `AS p`, `AS c` | Apodos cortos para cada tabla |
| `p.categoria` | "La columna categoria de la tabla p" |
| `ON p.x = c.y` | La regla para emparejar filas |

El `ON` va después del `JOIN` y antes del `WHERE`. Las columnas del `ON` pueden llamarse distinto en cada tabla; lo que importa es que tengan los **mismos valores**. La columna debe existir en las dos tablas: `product_id` no sirve para unir con `category`, porque esa tabla no la tiene.

### JOIN (inner) contra LEFT JOIN

- `JOIN` solo devuelve filas que encuentran pareja en las dos tablas. Las demás **desaparecen sin aviso**.
- `LEFT JOIN` conserva todas las filas de la tabla del `FROM`; donde no hay pareja, pone `NULL` en las columnas de la otra tabla.

En Olist, el `JOIN` de productos con categorías devolvía 32,328 filas en lugar de 32,951. Siempre conviene **contar filas antes y después** de un join.

Para encontrar las filas sin pareja:

```sql
SELECT p.categoria, COUNT(*) AS productos
FROM clean.products AS p
LEFT JOIN clean.category AS c
    ON p.categoria = c.category_pt
WHERE c.category_en IS NULL
GROUP BY p.categoria;
```

### ISNULL con otra columna

El reemplazo de `ISNULL` también puede ser una columna:

```sql
ISNULL(c.category_en, p.categoria) AS categoria_en
```

Si no hay traducción, usa el nombre original.

---

## 10. Fechas y cálculos

### CAST a date

Quita la hora de una fecha. Sirve para relacionar con un calendario que trabaja por día:

```sql
CAST(fecha_compra AS date) AS fecha
```

### DATEDIFF

Diferencia entre dos fechas en la unidad indicada:

```sql
DATEDIFF(day, fecha_compra, fecha_entrega_cliente) AS dias_entrega
```

Dentro van las **columnas reales**, no los nombres del molde (`fecha_inicio`, `fecha_fin`). Si alguna fecha es `NULL`, el resultado es `NULL`.

### CASE con varios casos

Cada caso es `WHEN condición THEN valor`, sin comas entre ellos. SQL Server los revisa en orden y se detiene en el primero que se cumple:

```sql
CASE
    WHEN fecha_entrega_cliente IS NULL THEN NULL
    WHEN fecha_entrega_cliente <= fecha_entrega_estimada THEN 1
    ELSE 0
END AS a_tiempo
```

- La comparación puede ser contra **otra columna**.
- El valor del resultado va después de `THEN`.
- `ELSE` va sin `=`, y todo termina con `END`.
- Si las primeras filas dan siempre el mismo resultado, comprueba con un conteo aparte que también existan los otros casos.

### Columna o filtro

Un `CASE` es una **columna**: va en el `SELECT`, antes del `FROM`. Un filtro va en el `WHERE`, después del `FROM`.

### ¿Cuándo hace falta un join?

Solo cuando necesitas columnas que están en otra tabla. Si todo está en una, no hay join. Las relaciones entre tablas de hechos y dimensiones también pueden hacerse después, en Power BI.

---

## 11. Power Query y relaciones en Power BI

### Calendario

Se generó en Power Query a partir de la primera y la última fecha de compra:

```
MinDate = List.Min(#"model fact_pedidos"[fecha]),
MaxDate = List.Max(#"model fact_pedidos"[fecha]),
NoDays  = Duration.Days(MaxDate - MinDate) + 1,
Origen  = List.Dates(MinDate, NoDays, #duration(1, 0, 0, 0))
```

- `#"..."` se usa cuando el nombre de la consulta tiene espacios.
- El `+ 1` incluye el último día.
- Las columnas de mes se calculan **desde la columna de fecha**. Si se seleccionan sobre la columna `Año`, Power Query interpreta 2016 como una fecha de 1905 y todas las filas dan mes 7.
- Año y mes deben quedar como número entero, no como texto ni fecha.
- En los nombres de paso conviene evitar ñ y acentos; en los nombres de columna sí se usan.

### Relaciones

- Las tablas de hechos no se relacionan entre sí; cada una se conecta a las dimensiones.
- La dirección del filtro va en una sola dirección: de la dimensión a la tabla de hechos. Con filtros en ambas direcciones aparecen "caminos ambiguos".
- Una relación **uno a uno** siempre filtra en ambas direcciones. Para poder elegir **Única**, se cambia a **Varios a uno**.
- La cardinalidad se lee de la tabla de **arriba** a la de **abajo** en la ventana: si arriba está la dimensión, es **Uno a varios (1:\*)**; si arriba está la tabla de hechos, es **Varios a uno (\*:1)**. Invertirla crea caminos raros y errores de ambigüedad.
- Una línea punteada es una relación inactiva.

---

## 12. Medidas DAX

### Medidas creadas

```dax
Venta total = SUM('model fact_ventas'[precio])

Pedidos = COUNTROWS('model fact_pedidos')

Ticket promedio =
DIVIDE([Venta total], DISTINCTCOUNT('model fact_ventas'[order_id]), 0)

% a tiempo = AVERAGE('model fact_pedidos'[a_tiempo])

Días promedio entrega = AVERAGE('model fact_pedidos'[dias_entrega])

Clientes únicos =
CALCULATE(
    DISTINCTCOUNT('model dim_clientes'[cliente_unico]),
    'model fact_pedidos'
)
```

### Reglas que aprendí

- **Columnas con tabla, medidas sin tabla:** `'model fact_ventas'[precio]` es columna; `[Venta total]` es medida.
- `DISTINCTCOUNT` recibe **una sola** columna.
- Forma de `DIVIDE`: `DIVIDE(numerador, denominador, 0)`. El `0` es lo que devuelve si el denominador es cero.
- El **promedio** de una columna de unos y ceros es el porcentaje de unos. `AVERAGE` ignora los vacíos, así que los pedidos sin entregar no cuentan.
- El formato **Porcentaje** multiplica por 100: 0.92 se muestra como 92%.
- Los conteos de personas o pedidos van con 0 decimales.
- Validar cada medida contra SQL: `SUM(precio)` en Power BI debe coincidir con `SELECT SUM(precio)` en la base.

### El filtro sigue la dirección de las relaciones

Al filtrar por año, todas las medidas cambiaron menos `Clientes únicos`. El filtro viaja de `dim_fecha` a las tablas de hechos, pero no regresa de las tablas de hechos a `dim_clientes`. Una medida que cuenta directamente en una dimensión no se entera de filtros que vienen de otra dimensión.

Solución: `CALCULATE` con la tabla de hechos como segundo argumento. Usa la tabla ya filtrada para filtrar la dimensión.

Prueba para detectarlo: poner las medidas en tarjetas, agregar una segmentación de año y ver cuáles **no** cambian.

### Rendimiento: los cálculos pesados van en SQL

La primera versión de `Clientes únicos` usaba `CALCULATE` con toda la tabla `fact_pedidos` como filtro para llegar a `dim_clientes`. Funcionaba en una tarjeta, pero en una gráfica por mes Power BI se trabó y se cerró.

Solución: agregar `cliente_unico` a `fact_pedidos` desde SQL (un `JOIN` con `clean.customers` en la vista) y contar directamente en la tabla de hechos:

```dax
Clientes unicos = DISTINCTCOUNT('model fact_pedidos'[cliente_unico])

Clientes recurrentes =
COUNTROWS(
    FILTER(
        VALUES('model fact_pedidos'[cliente_unico]),
        CALCULATE(COUNTROWS('model fact_pedidos')) > 1
    )
)

% clientes recurrentes = DIVIDE([Clientes recurrentes], [Clientes unicos], 0)
```

Regla: si una medida necesita cruzar tablas cada vez que se dibuja un visual, conviene hacer ese cruce **una sola vez** en la vista de SQL.

### CREATE OR ALTER VIEW

Reemplaza la definición de una vista que ya existe **conservando su nombre**, así Power BI no pierde la conexión, las relaciones ni las medidas. Cuidado: si se ejecuta el texto viejo con `ALTER`, corre sin error pero la vista queda igual. Después de cambiarla, en Power BI hay que dar **Inicio → Actualizar**.

### Guardar seguido

Power BI puede cerrarse sin guardar. Guardar con `Ctrl + S` después de cada visual, y no cerrarlo mientras está guardando: el archivo podría dañarse. La versión del repo en GitHub sirve de respaldo:

```bash
git checkout -- powerbi/olist_dashboard.pbix
```

---

## 13. SSMS

- Las líneas rojas de IntelliSense no siempre son errores reales: no reconoce tablas nuevas hasta actualizar su caché con `Ctrl + Shift + R`.
- La cuadrícula de resultados muestra solo las filas que caben; el total está en la barra inferior derecha.
