# Consultas SQL sobre AdventureWorks (SQL Server)

Trabajo práctico en equipo de **SQL**.

**Autores:** Sebastián Cristoff y Fedra Vaz

## De qué trata

Resolución de casos de análisis con **SQL Server Management Studio** sobre la base de ejemplo **AdventureWorks**, una base pública de Microsoft que simula una empresa de ventas de bicicletas y accesorios. Cada caso plantea un problema de negocio, y el informe explica qué devuelve cada consulta y las decisiones tomadas.

## Qué incluye

| Archivo | Contenido |
|---|---|
| `informe/demoSQL.pdf` | Informe completo, con las explicaciones, las consultas y los resultados. |
| `consultas/consultas.sql` | Las consultas del informe en texto, listas para copiar y ejecutar. |

La base de datos no está incluida en este repositorio.

## Qué se resolvió

| Caso | Tema |
|---|---|
| 1 | Revisión de la estructura de una tabla: clave primaria, tipos de dato y claves foráneas. |
| 2 | Análisis de consultas con LEFT JOIN y RIGHT JOIN, y su corrección con JOIN. |
| 3 | Detección y corrección de errores de sintaxis y de buenas prácticas, como el uso de alias. |
| 4 | Productos nunca vendidos, con filtros de precio, color y peso. |
| 5 | Total de ventas por cliente, con una CTE y manejo de valores nulos (19.119 registros). |
| 6 | Productos sin ventas, con y sin categoría (238 productos sin ventas, 29 de ellos con categoría). |
| 7 | Unidades de la categoría Bikes por compañía, con GROUP BY y HAVING (512 compañías). |
| 8 | Cantidad de órdenes y valor total por rango de importe, con CASE. |
| 9 | Clientes que compraron productos de modelo "Mountain", resuelto solo con subconsultas (9.717 clientes). |
| 10 | Búsqueda de una persona a partir de datos parciales de una tarjeta, con LIKE y LEN. |

## Conceptos aplicados

JOIN (INNER, LEFT, RIGHT) · GROUP BY y HAVING · funciones de agregación · CASE · CTE · subconsultas anidadas · filtros con LIKE, BETWEEN, IN e IS NULL · CONCAT e ISNULL · alias de tablas y columnas

## Cómo ejecutarlo

1. Tener SQL Server y la base AdventureWorks instalada.
2. Abrir `consultas/consultas.sql` en SQL Server Management Studio.
3. Ejecutar cada consulta por separado.

El caso 3.a usa el esquema `SalesLT`, que corresponde a AdventureWorksLT.

## Herramientas

SQL Server · SQL Server Management Studio · AdventureWorks
