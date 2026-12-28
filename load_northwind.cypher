// =========================================================================
// Neo4j Northwind Graph Database — Data Ingestion Script (11 CSV Files)
// =========================================================================

// 1. Create Uniqueness Constraints for fast lookups
CREATE CONSTRAINT IF NOT EXISTS FOR (c:Customer) REQUIRE c.customerID IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (p:Product) REQUIRE p.productID IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (o:Order) REQUIRE o.orderID IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (e:Employee) REQUIRE e.employeeID IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (s:Supplier) REQUIRE s.supplierID IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (cat:Category) REQUIRE cat.categoryID IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (sh:Shipper) REQUIRE sh.shipperID IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (r:Region) REQUIRE r.regionID IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (t:Territory) REQUIRE t.territoryID IS UNIQUE;

// 2. Load Nodes
LOAD CSV WITH HEADERS FROM 'file:///categories.csv' AS row
MERGE (cat:Category {categoryID: toInteger(row.categoryID)})
SET cat.categoryName = row.categoryName, cat.description = row.description;

LOAD CSV WITH HEADERS FROM 'file:///suppliers.csv' AS row
MERGE (s:Supplier {supplierID: toInteger(row.supplierID)})
SET s.companyName = row.companyName, s.contactName = row.contactName,
    s.city = row.city, s.country = row.country;

LOAD CSV WITH HEADERS FROM 'file:///products.csv' AS row
MERGE (p:Product {productID: toInteger(row.productID)})
SET p.productName = row.productName,
    p.unitPrice = toFloat(row.unitPrice),
    p.unitsInStock = toInteger(row.unitsInStock),
    p.discontinued = toInteger(row.discontinued) = 1;

LOAD CSV WITH HEADERS FROM 'file:///customers.csv' AS row
MERGE (c:Customer {customerID: row.customerID})
SET c.companyName = row.companyName, c.contactName = row.contactName,
    c.city = row.city, c.country = row.country;

LOAD CSV WITH HEADERS FROM 'file:///employees.csv' AS row
MERGE (e:Employee {employeeID: toInteger(row.employeeID)})
SET e.firstName = row.firstName, e.lastName = row.lastName,
    e.title = row.title, e.city = row.city, e.country = row.country;

LOAD CSV WITH HEADERS FROM 'file:///shippers.csv' AS row
MERGE (sh:Shipper {shipperID: toInteger(row.shipperID)})
SET sh.companyName = row.companyName, sh.phone = row.phone;

LOAD CSV WITH HEADERS FROM 'file:///regions.csv' AS row
MERGE (r:Region {regionID: toInteger(row.regionID)})
SET r.regionDescription = row.regionDescription;

LOAD CSV WITH HEADERS FROM 'file:///territories.csv' AS row
MERGE (t:Territory {territoryID: row.territoryID})
SET t.territoryDescription = row.territoryDescription;

LOAD CSV WITH HEADERS FROM 'file:///orders.csv' AS row
MERGE (o:Order {orderID: toInteger(row.orderID)})
SET o.orderDate = row.orderDate, o.freight = toFloat(row.freight),
    o.shipCity = row.shipCity, o.shipCountry = row.shipCountry;

// 3. Load Relationships
LOAD CSV WITH HEADERS FROM 'file:///products.csv' AS row
MATCH (p:Product {productID: toInteger(row.productID)})
MATCH (cat:Category {categoryID: toInteger(row.categoryID)})
MATCH (s:Supplier {supplierID: toInteger(row.supplierID)})
MERGE (p)-[:PART_OF]->(cat)
MERGE (s)-[:SUPPLIES]->(p);

LOAD CSV WITH HEADERS FROM 'file:///orders.csv' AS row
MATCH (o:Order {orderID: toInteger(row.orderID)})
MATCH (c:Customer {customerID: row.customerID})
MATCH (e:Employee {employeeID: toInteger(row.employeeID)})
MATCH (sh:Shipper {shipperID: toInteger(row.shipVia)})
MERGE (c)-[:PURCHASED]->(o)
MERGE (e)-[:SOLD]->(o)
MERGE (o)-[:SHIPPED_VIA]->(sh);

LOAD CSV WITH HEADERS FROM 'file:///order-details.csv' AS row
MATCH (o:Order {orderID: toInteger(row.orderID)})
MATCH (p:Product {productID: toInteger(row.productID)})
MERGE (o)-[r:ORDERS]->(p)
SET r.unitPrice = toFloat(row.unitPrice),
    r.quantity = toInteger(row.quantity),
    r.discount = toFloat(row.discount);

LOAD CSV WITH HEADERS FROM 'file:///employees.csv' AS row
WITH row WHERE row.reportsTo IS NOT NULL AND row.reportsTo <> 'NULL'
MATCH (e:Employee {employeeID: toInteger(row.employeeID)})
MATCH (m:Employee {employeeID: toInteger(row.reportsTo)})
MERGE (e)-[:REPORTS_TO]->(m);

LOAD CSV WITH HEADERS FROM 'file:///territories.csv' AS row
MATCH (t:Territory {territoryID: row.territoryID})
MATCH (r:Region {regionID: toInteger(row.regionID)})
MERGE (t)-[:IN_REGION]->(r);

LOAD CSV WITH HEADERS FROM 'file:///employee-territories.csv' AS row
MATCH (e:Employee {employeeID: toInteger(row.employeeID)})
MATCH (t:Territory {territoryID: row.territoryID})
MERGE (e)-[:COVERS]->(t);
