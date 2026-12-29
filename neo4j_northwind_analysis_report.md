# Neo4j Northwind Graph Analysis — Project Report

**Author:** Portfolio Project  
**Course Reference:** *Neo4j: Thinking in Graphs* — Dr. Hammar Nesrine  
**Environment:** Neo4j Desktop 2.4.1 (`northwind-db`)  
**Dataset:** Northwind (11 CSV files)  
**Query Language:** Cypher

---

## 1. Executive Summary

This project transforms the classic relational **Northwind** database (11 CSV files) into a unified **Property Graph** inside **Neo4j Desktop 2.4.1**. Following the methodology of the *Thinking in Graphs* course, all entities were modeled as labeled nodes with uniqueness constraints, and foreign-key relationships were converted into direct, typed, directed edges.

We executed **11 Cypher queries** covering:
- **Graph Validation** (`MATCH`, `labels()`, `count()`)
- **Full CRUD Lifecycle** (`CREATE`, `MERGE`, `SET +=`, `REMOVE`, `DETACH DELETE`)
- **Conditional Filtering** (`WHERE`, `IN`, `AND`, `IS NOT NULL`, `STARTS WITH`, `EXISTS {}`)
- **Sorting & Pagination** (`ORDER BY`, `SKIP`, `LIMIT`)
- **Aggregations & Chaining** (`WITH`, `count()`, `collect()`)
- **Multi-Hop Pattern Matching** (`DISTINCT`)

Key finding: **89 out of 91** customers (97.8%) are active and have placed at least one order, and **5 categories** account for 10 or more products each (led by *Confections* with 13 products).

---

## 2. Dataset & Graph Schema

The 11 source CSV files were imported using `load_northwind.cypher` into 9 node labels and 8 primary relationship types.

| Node Label | Count | Source CSV | Key Properties |
| :--- | ---: | :--- | :--- |
| `Order` | 830 | `orders.csv` | `orderID`, `orderDate`, `freight`, `shipCity`, `shipCountry` |
| `Customer` | 91 | `customers.csv` | `customerID`, `companyName`, `contactName`, `city`, `country` |
| `Product` | 77 | `products.csv` | `productID`, `productName`, `unitPrice`, `unitsInStock`, `discontinued` |
| `Territory` | 53 | `territories.csv` | `territoryID`, `territoryDescription` |
| `Supplier` | 29 | `suppliers.csv` | `supplierID`, `companyName`, `contactName`, `city`, `country` |
| `Employee` | 9 | `employees.csv` | `employeeID`, `firstName`, `lastName`, `title`, `city`, `country` |
| `Category` | 8 | `categories.csv` | `categoryID`, `categoryName`, `description` |
| `Region` | 4 | `regions.csv` | `regionID`, `regionDescription` |
| `Shipper` | 3 | `shippers.csv` | `shipperID`, `companyName`, `phone` |

**Core Relationships:**
- `(:Customer)-[:PURCHASED]->(:Order)`
- `(:Employee)-[:SOLD]->(:Order)`
- `(:Order)-[:SHIPPED_VIA]->(:Shipper)`
- `(:Order)-[:ORDERS {unitPrice, quantity, discount}]->(:Product)`
- `(:Product)-[:PART_OF]->(:Category)`
- `(:Supplier)-[:SUPPLIES]->(:Product)`
- `(:Employee)-[:REPORTS_TO]->(:Employee)`
- `(:Employee)-[:COVERS]->(:Territory)-[:IN_REGION]->(:Region)`

---

## 3. Graph Validation (`RESULT1`)

**Objective:** Verify that every CSV file was ingested completely without missing records.

```cypher
MATCH (n)
RETURN labels(n)[0] AS Label, count(*) AS Total
ORDER BY Total DESC;
```

**Results:**

| Label | Total Nodes |
| :--- | ---: |
| `Order` | 830 |
| `Customer` | 91 |
| `Product` | 77 |
| `Territory` | 53 |
| `Supplier` | 29 |
| `Employee` | 9 |
| `Category` | 8 |
| `Region` | 4 |
| `Shipper` | 3 |

*Status:* Verified — all node counts match the source CSV files exactly.

---

## 4. Part 1 & 2: CRUD Operations

### Q1 — `CREATE`: Add a New Demo Customer
**Objective:** Create a new `Customer` node representing *Atlas Tech* in Algiers, Algeria.

```cypher
CREATE (c:Customer {customerID: 'DEMO1', companyName: 'Atlas Tech', city: 'Algiers', country: 'Algeria'})
RETURN c;
```

**Visualization:**  
![Atlas Tech Node](images/visualisation%20RESULT2.png)

---

### Q2 — `MERGE`: Add a Demo Product Without Duplicates
**Objective:** Use `MERGE` with `ON CREATE SET` to safely add a product node without violating uniqueness constraints.

```cypher
MERGE (p:Product {productID: 999})
ON CREATE SET p.productName = 'Deglet Nour Dates', p.unitPrice = 15.0, p.unitsInStock = 100
RETURN p;
```

**Visualization:**  
![Deglet Nour Dates Node](images/visualisationRESULT3.png)

---

### Q3 — `SET +=`: Update Multiple Properties on a Node
**Objective:** Add `contactName` and `active` properties to the demo customer in a single operation.

```cypher
MATCH (c:Customer {customerID: 'DEMO1'})
SET c += {contactName: 'Mohamed', active: true}
RETURN c.companyName AS Company, c.contactName AS Contact, c.active AS Active;
```

**Results:**

| Company | Contact | Active |
| :--- | :--- | :---: |
| Atlas Tech | Mohamed | `true` |

---

### Q4 — `REMOVE`: Remove a Property
**Objective:** Remove the temporary `active` property from the `DEMO1` customer node.

```cypher
MATCH (c:Customer {customerID: 'DEMO1'})
REMOVE c.active
RETURN c;
```

**Visualization:**  
![Atlas Tech After Remove](images/visualisationRESULT5.png)

---

### Q5 — `DETACH DELETE`: Clean Up Demo Nodes
**Objective:** Safely delete the temporary demo nodes and any attached relationships after testing.

```cypher
MATCH (n)
WHERE n.customerID = 'DEMO1' OR n.productID = 999
DETACH DELETE n;
```

---

## 5. Part 3: Filters, Sorting & Aggregations

### Q6 — `WHERE`, `IN`, `AND`, `IS NOT NULL`: Customers in France, Germany, and UK
**Objective:** Filter customers located in three European countries who have a recorded city, sorted by country and city.

```cypher
MATCH (c:Customer)
WHERE c.country IN ['France', 'Germany', 'UK'] AND c.city IS NOT NULL
RETURN c.companyName AS Customer, c.city AS City, c.country AS Country
ORDER BY c.country, c.city;
```

**Results (20 customers total: 2 France, 11 Germany, 7 UK):**

| Customer | City | Country |
| :--- | :--- | :--- |
| Vins et alcools Chevalier | Reims | France |
| La maison d'Asie | Toulouse | France |
| Drachenblut Delikatessen | Aachen | Germany |
| Alfreds Futterkiste | Berlin | Germany |
| Königlich Essen | Brandenburg | Germany |
| QUICK-Stop | Cunewalde | Germany |
| Lehmanns Marktstand | Frankfurt a.M. | Germany |
| Ottilies Käseladen | Köln | Germany |
| Morgenstern Gesundkost | Leipzig | Germany |
| Blauer See Delikatessen | Mannheim | Germany |
| Frankenversand | München | Germany |
| Toms Spezialitäten | Münster | Germany |
| Die Wandernde Kuh | Stuttgart | Germany |
| Island Trading | Cowes | UK |
| Around the Horn | London | UK |
| B's Beverages | London | UK |
| Consolidated Holdings | London | UK |
| Eastern Connection | London | UK |
| North/South | London | UK |
| Seven Seas Imports | London | UK |

---

### Q7 — `STARTS WITH`: Products Starting with `'C'`
**Objective:** Retrieve all products whose names begin with `'C'`, ordered from highest to lowest unit price.

```cypher
MATCH (p:Product)
WHERE p.productName STARTS WITH 'C'
RETURN p.productName AS Product, p.unitPrice AS Price
ORDER BY p.unitPrice DESC;
```

**Results (9 products):**

| Product | Price |
| :--- | ---: |
| Côte de Blaye | 263.50 |
| Carnarvon Tigers | 62.50 |
| Camembert Pierrot | 34.00 |
| Chef Anton's Cajun Seasoning | 22.00 |
| Chef Anton's Gumbo Mix | 21.35 |
| Chang | 19.00 |
| Chai | 18.00 |
| Chartreuse verte | 18.00 |
| Chocolade | 12.75 |

---

### Q8 — `EXISTS {}`: Count Active Customers
**Objective:** Check pattern existence to count customers who have placed at least one order.

```cypher
MATCH (c:Customer)
WHERE EXISTS { (c)-[:PURCHASED]->(:Order) }
RETURN count(c) AS ActiveCustomers;
```

**Results:**

| ActiveCustomers |
| ---: |
| **89** |

*Insight:* Out of 91 total customers in the database, **89** have placed at least one order, leaving only 2 inactive customers.

---

### Q9 — `ORDER BY`, `SKIP`, `LIMIT`: Product Price Pagination
**Objective:** Skip the 2 most expensive products and return the next 5 most expensive products.

```cypher
MATCH (p:Product)
RETURN p.productName AS Product, p.unitPrice AS Price
ORDER BY p.unitPrice DESC
SKIP 2
LIMIT 5;
```

**Results:**

| Product | Price |
| :--- | ---: |
| Mishi Kobe Niku | 97.00 |
| Sir Rodney's Marmalade | 81.00 |
| Carnarvon Tigers | 62.50 |
| Raclette Courdavault | 55.00 |
| Manjimup Dried Apples | 53.00 |

---

### Q10 — `WITH`, `count()`, `collect()`: High-Volume Categories
**Objective:** Group products by category, filter for categories with 10 or more products using `WITH`, and return a sample list of 3 product names.

```cypher
MATCH (p:Product)-[:PART_OF]->(c:Category)
WITH c, count(p) AS ProductCount, collect(p.productName)[0..3] AS SampleProducts
WHERE ProductCount >= 10
RETURN c.categoryName AS Category, ProductCount, SampleProducts
ORDER BY ProductCount DESC;
```

**Results:**

| Category | ProductCount | SampleProducts |
| :--- | ---: | :--- |
| Confections | 13 | Pavlova, Teatime Chocolate Biscuits, Sir Rodney's Marmalade |
| Beverages | 12 | Chai, Chang, Guaraná Fantástica |
| Condiments | 12 | Aniseed Syrup, Chef Anton's Cajun Seasoning, Chef Anton's Gumbo Mix |
| Seafood | 12 | Ikura, Konbu, Carnarvon Tigers |
| Dairy Products | 10 | Queso Cabrales, Queso Manchego La Pastora, Gorgonzola Telino |

---

## 6. Bonus: Multi-Hop Pattern Matching

### Q11 — Distinct Products Purchased by `ALFKI`
**Objective:** Traverse the path `Customer → Order → Product` to list every distinct product bought by customer `ALFKI` in alphabetical order.

```cypher
MATCH (:Customer {customerID: 'ALFKI'})-[:PURCHASED]->(:Order)-[:ORDERS]->(p:Product)
RETURN DISTINCT p.productName AS ProductBoughtByALFKI
ORDER BY ProductBoughtByALFKI;
```

**Results (11 distinct products):**

| # | Product Name |
| :---: | :--- |
| 1 | Aniseed Syrup |
| 2 | Chartreuse verte |
| 3 | Escargots de Bourgogne |
| 4 | Flotemysost |
| 5 | Grandma's Boysenberry Spread |
| 6 | Lakkalikööri |
| 7 | Original Frankfurter grüne Soße |
| 8 | Raclette Courdavault |
| 9 | Rössle Sauerkraut |
| 10 | Spegesild |
| 11 | Vegie-spread |

---

### Q12 — Multi-Entity Relationship Network Visualization

**Objective:** Visualize the end-to-end connected graph linking Customers, Orders, Products, Categories, and Suppliers.

```cypher
MATCH path = (c:Customer)-[:PURCHASED]->(o:Order)-[:ORDERS]->(p:Product)-[:PART_OF]->(cat:Category)
OPTIONAL MATCH path2 = (s:Supplier)-[:SUPPLIES]->(p)
RETURN path, path2
LIMIT 25;
```
**Visualization:**
![Northwind Relationship Network](images/northwind_graph_network.png)
---

## 7. Conclusion

By migrating the 11-file **Northwind** dataset into **Neo4j**, multi-table queries (such as tracing a customer's purchased products across orders and line items) become intuitive pattern traversals instead of complex SQL `JOIN` statements. Every core Cypher concept from *Thinking in Graphs* was successfully executed, validated, and documented with reproducible exports and visualizations.
