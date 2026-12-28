// =========================================================================
// Neo4j Northwind Graph Analysis — Cypher Queries
// Based on: "Neo4j: Thinking in Graphs" (Dr. Hammar Nesrine)
// =========================================================================

// -------------------------------------------------------------------------
// VALIDATION: NODE COUNTS
// -------------------------------------------------------------------------
MATCH (n)
RETURN labels(n)[0] AS Label, count(*) AS Total
ORDER BY Total DESC;

// -------------------------------------------------------------------------
// PART 1 & 2: CRUD OPERATIONS (CREATE, MERGE, SET, REMOVE, DETACH DELETE)
// -------------------------------------------------------------------------

// Q1 [CREATE]: Add a new demo customer node (Atlas Tech) located in Algiers, Algeria.
// Note: Use MERGE instead of CREATE if running multiple times due to UNIQUE constraint on customerID.
CREATE (c:Customer {customerID: 'DEMO1', companyName: 'Atlas Tech', city: 'Algiers', country: 'Algeria'})
RETURN c;

// Q2 [MERGE]: Add a demo product node (Deglet Nour Dates) without creating duplicates.
MERGE (p:Product {productID: 999})
ON CREATE SET p.productName = 'Deglet Nour Dates', p.unitPrice = 15.0, p.unitsInStock = 100
RETURN p;

// Q3 [SET +=]: Update the demo customer by adding multiple properties (contactName and active status).
MATCH (c:Customer {customerID: 'DEMO1'})
SET c += {contactName: 'Mohamed', active: true}
RETURN c.companyName AS Company, c.contactName AS Contact, c.active AS Active;

// Q4 [REMOVE]: Remove the 'active' property from the demo customer node.
MATCH (c:Customer {customerID: 'DEMO1'})
REMOVE c.active
RETURN c;

// Q5 [DETACH DELETE]: Clean up the database by deleting the demo customer and demo product nodes along with any links.
// Run this query after testing Q1–Q4.
MATCH (n)
WHERE n.customerID = 'DEMO1' OR n.productID = 999
DETACH DELETE n;


// -------------------------------------------------------------------------
// PART 3: FILTERS, SORTING & AGGREGATIONS
// -------------------------------------------------------------------------

// Q6 [WHERE, IN, AND, IS NOT NULL]: List all customers located in France, Germany, or the UK who have a recorded city, sorted by country and city.
MATCH (c:Customer)
WHERE c.country IN ['France', 'Germany', 'UK'] AND c.city IS NOT NULL
RETURN c.companyName AS Customer, c.city AS City, c.country AS Country
ORDER BY c.country, c.city;

// Q7 [STARTS WITH]: Find all products whose name starts with the letter 'C', sorted from most expensive to cheapest.
MATCH (p:Product)
WHERE p.productName STARTS WITH 'C'
RETURN p.productName AS Product, p.unitPrice AS Price
ORDER BY p.unitPrice DESC;

// Q8 [EXISTS {}]: Count how many customers have placed at least one order.
MATCH (c:Customer)
WHERE EXISTS { (c)-[:PURCHASED]->(:Order) }
RETURN count(c) AS ActiveCustomers;

// Q9 [ORDER BY, SKIP, LIMIT]: Paginate products by price—skip the top 2 most expensive products and return the next 5.
MATCH (p:Product)
RETURN p.productName AS Product, p.unitPrice AS Price
ORDER BY p.unitPrice DESC
SKIP 2
LIMIT 5;

// Q10 [WITH, count(), collect()]: Find categories that have 10 or more products, and list a sample of up to 3 product names per category.
MATCH (p:Product)-[:PART_OF]->(c:Category)
WITH c, count(p) AS ProductCount, collect(p.productName)[0..3] AS SampleProducts
WHERE ProductCount >= 10
RETURN c.categoryName AS Category, ProductCount, SampleProducts
ORDER BY ProductCount DESC;


// -------------------------------------------------------------------------
// BONUS: MULTI-HOP PATTERN MATCHING
// -------------------------------------------------------------------------

// Q11 [Pattern Matching & DISTINCT]: List all distinct products ever bought by the customer 'ALFKI', sorted alphabetically.
MATCH (:Customer {customerID: 'ALFKI'})-[:PURCHASED]->(:Order)-[:ORDERS]->(p:Product)
RETURN DISTINCT p.productName AS ProductBoughtByALFKI
ORDER BY ProductBoughtByALFKI;
