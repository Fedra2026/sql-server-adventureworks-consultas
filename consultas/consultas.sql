/* =====================================================================
   Consultas SQL sobre la base AdventureWorks (SQL Server)
   Trabajo práctico en equipo: Sebastián Cristoff y Fedra Vaz
   Los resultados citados son los que figuran en el informe (informe/demoSQL.pdf).
   ===================================================================== */


/* ---------------------------------------------------------------------
   CASO 2.1 - Clientes con teléfono
   Consulta original: LEFT JOIN + WHERE ... IS NOT NULL.
   Corrección: como solo interesan los clientes con teléfono, alcanza con JOIN.
   --------------------------------------------------------------------- */
SELECT CONCAT(p.LastName, ',' , p.FirstName) AS CustomerName,
       ph.PhoneNumber
FROM Sales.Customer AS c
JOIN Person.Person AS p
    ON c.PersonID = p.BusinessEntityID
JOIN Person.PersonPhone AS ph
    ON p.BusinessEntityID = ph.BusinessEntityID;


/* ---------------------------------------------------------------------
   CASO 2.2 - Ventas totales por producto de bicicleta
   Corrección: se usa JOIN en lugar de RIGHT JOIN, porque no hay productos
   vendidos que no estén en Production.Product.
   --------------------------------------------------------------------- */
SELECT p.ProductNumber,
       p.Name,
       SUM(sod.LineTotal) AS Total
FROM Production.Product AS p
JOIN Sales.SalesOrderDetail AS sod
    ON p.ProductID = sod.ProductID
WHERE ProductNumber LIKE 'BK-[^R]%[0-9][0-9]'
GROUP BY ProductNumber, p.Name;


/* ---------------------------------------------------------------------
   CASO 3.a - Órdenes de venta por compañía
   Error de la consulta original: se usaba IN en la condición del JOIN.
   En un JOIN los campos se relacionan con el signo igual.
   (Usa el esquema SalesLT.)
   --------------------------------------------------------------------- */
SELECT c.CompanyName, soh.SalesOrderID, soh.TotalDue
FROM SalesLT.Customer AS c
JOIN SalesLT.SalesOrderHeader AS soh
    ON soh.CustomerID = c.CustomerID;


/* ---------------------------------------------------------------------
   CASO 3.b - Detalle de productos comprados por el cliente 11107
   Mejora: alias para cada tabla, para evitar ambigüedades y simplificar.
   --------------------------------------------------------------------- */
SELECT sod.OrderQty, pr.Name, pr.ListPrice
FROM Sales.SalesOrderHeader AS soh
JOIN Sales.SalesOrderDetail AS sod
    ON soh.SalesOrderID = sod.SalesOrderID
JOIN Production.Product AS pr
    ON sod.ProductID = pr.ProductID
WHERE soh.CustomerID = 11107;


/* ---------------------------------------------------------------------
   CASO 4 - Productos nunca vendidos
   Precio de lista entre 25 y 250, color rojo, negro o blanco, peso no nulo.
   Ordenados por precio de lista de mayor a menor.
   Resultado: 1 registro.
   --------------------------------------------------------------------- */
SELECT *
FROM Production.Product AS pp
LEFT JOIN Sales.SalesOrderDetail AS sod
    ON pp.ProductID = sod.ProductID
WHERE sod.ProductID IS NULL
  AND pp.ListPrice BETWEEN 25 AND 250
  AND pp.Color IN ('Red', 'Black', 'White')
  AND pp.Weight IS NOT NULL
ORDER BY pp.ListPrice DESC;


/* ---------------------------------------------------------------------
   CASO 5 - Total de ventas por cliente (con CTE)
   Nombre del contacto y de la empresa en un mismo campo.
   Las facturas sin tienda se muestran como "Sin Tienda".
   Resultado: 19.119 registros.
   --------------------------------------------------------------------- */
WITH VentasXCliente AS (
    SELECT
        c.CustomerID,
        p.FirstName,
        p.LastName,
        s.Name AS NombreTienda,
        SUM(soh.TotalDue) AS TotalVentas
    FROM Sales.Customer AS c
    INNER JOIN Person.Person AS p
        ON c.PersonID = p.BusinessEntityID
    LEFT JOIN Sales.Store AS s
        ON c.StoreID = s.BusinessEntityID
    INNER JOIN Sales.SalesOrderHeader AS soh
        ON c.CustomerID = soh.CustomerID
    GROUP BY
        c.CustomerID,
        p.FirstName,
        p.LastName,
        s.Name
)
SELECT
    CONCAT(LastName, ', ', FirstName, ' - ', ISNULL(NombreTienda, 'Sin Tienda')) AS [Cliente - Tienda],
    TotalVentas AS [Ventas por Cliente]
FROM VentasXCliente
ORDER BY TotalVentas DESC;


/* ---------------------------------------------------------------------
   CASO 6 - Productos sin órdenes de venta, con y sin categoría
   Resultado: 238 productos sin ventas (solo 29 de ellos tienen categoría).
   --------------------------------------------------------------------- */
SELECT pc.Name AS 'Categoría',
       p.Name AS 'Productos Sin Ventas con y sin Categoría'
FROM Production.Product AS p
LEFT JOIN Sales.SalesOrderDetail AS sod
    ON p.ProductID = sod.ProductID
LEFT JOIN Production.ProductSubcategory AS ps
    ON p.ProductSubcategoryID = ps.ProductSubcategoryID
LEFT JOIN Production.ProductCategory AS pc
    ON ps.ProductCategoryID = pc.ProductCategoryID
WHERE sod.ProductID IS NULL
ORDER BY p.Name;


/* ---------------------------------------------------------------------
   CASO 7 - Unidades de la categoría "Bikes" por compañía
   Solo las compañías con más de 3 unidades, de mayor a menor.
   Resultado: 512 compañías.
   --------------------------------------------------------------------- */
SELECT SUM(sod.OrderQty) AS 'Unidades Vendidas',
       sto.Name AS 'Compañía'
FROM Sales.SalesOrderDetail AS sod
JOIN Production.Product AS pr
    ON sod.ProductID = pr.ProductID
JOIN Production.ProductSubcategory AS sub
    ON pr.ProductSubcategoryID = sub.ProductSubcategoryID
JOIN Production.ProductCategory AS cat
    ON sub.ProductCategoryID = cat.ProductCategoryID
JOIN Sales.SalesOrderHeader AS soh
    ON sod.SalesOrderID = soh.SalesOrderID
JOIN Sales.Customer AS cus
    ON soh.CustomerID = cus.CustomerID
JOIN Sales.Store AS sto
    ON cus.StoreID = sto.BusinessEntityID
WHERE cat.Name = 'Bikes'
GROUP BY sto.Name
HAVING SUM(sod.OrderQty) > 3
ORDER BY SUM(sod.OrderQty) DESC;


/* ---------------------------------------------------------------------
   CASO 8 - Cantidad de órdenes y valor total por rango de importe
   Clasifica cada orden de venta en un rango según su importe.
   --------------------------------------------------------------------- */
SELECT Rango = CASE WHEN soh.TotalDue BETWEEN 0 AND 99.9999 THEN '1-0-99.9999'
                    WHEN soh.TotalDue BETWEEN 100 AND 499.9999 THEN '2-100-499.9999'
                    WHEN soh.TotalDue BETWEEN 500 AND 999.9999 THEN '3-500-999.9999'
                    WHEN soh.TotalDue BETWEEN 1000 AND 9999.9999 THEN '4-1000-9999.9999'
                    ELSE '5-10000 en adelante' END,
       COUNT(soh.SalesOrderID) AS 'Cantidad de Ordenes',
       SUM(soh.TotalDue) AS 'Valor Total'
FROM Sales.SalesOrderHeader AS soh
GROUP BY (CASE WHEN soh.TotalDue BETWEEN 0 AND 99.9999 THEN '1-0-99.9999'
               WHEN soh.TotalDue BETWEEN 100 AND 499.9999 THEN '2-100-499.9999'
               WHEN soh.TotalDue BETWEEN 500 AND 999.9999 THEN '3-500-999.9999'
               WHEN soh.TotalDue BETWEEN 1000 AND 9999.9999 THEN '4-1000-9999.9999'
               ELSE '5-10000 en adelante' END)
ORDER BY Rango;


/* ---------------------------------------------------------------------
   CASO 9 - Clientes que compraron productos de un modelo "Mountain"
   Resuelto solo con subconsultas (sin JOIN).
   Resultado: 9.717 clientes.
   --------------------------------------------------------------------- */
SELECT per.BusinessEntityID AS 'CódigoCliente', per.FirstName, per.LastName
FROM Person.Person AS per
WHERE per.BusinessEntityID IN (
    SELECT cus.PersonID
    FROM Sales.Customer AS cus
    WHERE cus.CustomerID IN (
        SELECT soh.CustomerID
        FROM Sales.SalesOrderHeader AS soh
        WHERE soh.SalesOrderID IN (
            SELECT sod.SalesOrderID
            FROM Sales.SalesOrderDetail AS sod
            WHERE sod.ProductID IN (
                SELECT pro.ProductID
                FROM Production.Product AS pro
                WHERE pro.ProductModelID IN (
                    SELECT mod.ProductModelID
                    FROM Production.ProductModel AS mod
                    WHERE mod.Name LIKE '%Mountain%'))))
)
ORDER BY per.BusinessEntityID;


/* ---------------------------------------------------------------------
   CASO 10 - Persona con tarjeta fraudulenta
   Datos conocidos: la tarjeta comienza con 7 y termina en 105, no vence en
   el segundo semestre y el apellido tiene menos de 4 caracteres.
   --------------------------------------------------------------------- */
SELECT CONCAT('Nombre Completo:', ' ', pp.FirstName, ' ', pp.LastName, ' - ',
              'Tarjeta:', ' ', cc.CardNumber, ' ',
              'Ven:', ' ', cc.ExpMonth, '/', cc.ExpYear) AS 'Persona con Tarjeta Fraudulenta'
FROM Sales.CreditCard AS cc
JOIN Sales.PersonCreditCard AS pcc
    ON cc.CreditCardID = pcc.CreditCardID
JOIN Person.Person AS pp
    ON pcc.BusinessEntityID = pp.BusinessEntityID
WHERE cc.CardNumber LIKE '7%105'
  AND cc.ExpMonth < 7
  AND LEN(pp.LastName) < 4;
