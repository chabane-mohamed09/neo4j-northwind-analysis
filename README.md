# Neo4j Northwind Graph Analysis

![Neo4j](https://img.shields.io/badge/Neo4j-2.4.1-008CC1?style=for-the-badge&logo=neo4j&logoColor=white)
![Cypher](https://img.shields.io/badge/Language-Cypher-4581C3?style=for-the-badge)
![Dataset](https://img.shields.io/badge/Dataset-Northwind%20(11%20CSVs)-orange?style=for-the-badge)

A graph database modeling and analytical project built with **Neo4j Desktop 2.4.1** and **Cypher**, transforming the classic **Northwind** relational dataset (11 CSV files) into a unified **Property Graph**. This project applies core concepts from the *Neo4j: Thinking in Graphs* course (Dr. Hammar Nesrine), covering CRUD operations, pattern matching, filtering, pagination, and aggregations.

---

## 🛠️ Tech Stack
- **Graph Database:** Neo4j Desktop 2.4.1 (`northwind-db`)
- **Query Language:** Cypher
- **Dataset:** Northwind (11 CSV files: `categories`, `customers`, `employees`, `employee-territories`, `orders`, `order-details`, `products`, `regions`, `shippers`, `suppliers`, `territories`)
- **Outputs & Documentation:** Markdown, JSON exports, PNG graph visualizations

---

## 🕸️ Graph Schema Overview

All 11 CSV files were ingested using uniqueness constraints into **9 node labels** and **8 primary relationship types**:

| Node Label | Total Nodes | Source File |
| :--- | ---: | :--- |
| `Order` | 830 | `orders.csv` |
| `Customer` | 91 | `customers.csv` |
| `Product` | 77 | `products.csv` |
| `Territory` | 53 | `territories.csv` |
| `Supplier` | 29 | `suppliers.csv` |
| `Employee` | 9 | `employees.csv` |
| `Category` | 8 | `categories.csv` |
| `Region` | 4 | `regions.csv` |
| `Shipper` | 3 | `shippers.csv` |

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

## 📂 Repository Structure

```text
neo4j-northwind-analysis/
├── README.md                 # Project overview and quickstart guide
├── Report.md                 # Full analytical report with queries, tables & visuals
├── load_northwind.cypher     # Constraints, node ingestion, and relationship script
├── northwind_queries.cypher  # 11 Cypher queries covering CRUD, filters & aggregations
├── results/                  # Exported JSON query results from Neo4j Desktop
└── images/                   # PNG graph visualizations
```

---

## 🔍 Key Highlights & Queries Covered
- **Data Ingestion & Validation:** Loaded all 11 CSV files with `UNIQUE` constraints and verified node counts (`MATCH`, `labels()`, `count()`).
- **CRUD Lifecycle:** Executed `CREATE`, `MERGE`, `SET +=`, `REMOVE`, and `DETACH DELETE` using demo nodes (*Atlas Tech* and *Deglet Nour Dates*).
- **Filtering & Pattern Existence:** Applied `WHERE`, `IN`, `AND`, `IS NOT NULL`, `STARTS WITH`, and `EXISTS {}`.
- **Sorting, Pagination & Aggregations:** Implemented `ORDER BY`, `SKIP`, `LIMIT`, `WITH`, `count()`, and `collect()`.
- **Multi-Hop Pattern Matching:** Traversed `Customer → Order → Product` with `DISTINCT` to find all 11 unique products bought by customer `ALFKI`.
- **Key Insight:** **89 out of 91** customers (97.8%) are active (have placed at least one order), and **5 categories** contain 10 or more products each.

---

## 🚀 How to Run This Project

1. Open **Neo4j Desktop 2.4.1** and create a new local database instance named `northwind-db`.
2. Copy the 11 **Northwind CSV files** directly into the instance's `import/` folder.
3. Start the database and open the **Query** tool.
4. Run `load_northwind.cypher` to create uniqueness constraints, nodes, and relationships.
5. Execute the queries in `northwind_queries.cypher` one by one and explore the results in **Table**, **Raw**, or **Graph** view.

---

## 📄 Full Report
For complete Cypher queries, result tables, insights, and PNG visualizations, see **[Report.md](./Report.md)**.
