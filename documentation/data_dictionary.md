
# Data Dictionary
## Weekly Business Intelligence Dashboard

### 1. Purpose

This document describes the database tables, columns, data types and relationships used in the Weekly Business Intelligence Dashboard project.

The database contains fictional retail data for sales, products, branches, inventory and customer returns.

### 2. Database Tables

#### Table: Branches

Stores information about retail branches.

| Column | Data Type | Description |
|---|---|---|
| BranchID | INT | Unique branch identifier (Primary Key) |
| BranchName | VARCHAR(100) | Name of the branch |
| City | VARCHAR(100) | City where the branch operates |

#### Table: Products

Stores product information.

| Column | Data Type | Description |
|---|---|---|
| ProductID | INT | Unique product identifier (Primary Key) |
| ProductName | VARCHAR(150) | Name of the product |
| Category | VARCHAR(100) | Product category |

#### Table: Sales

Stores individual sales transactions.

| Column | Data Type | Description |
|---|---|---|
| SaleID | INT | Unique sales transaction identifier (Primary Key) |
| SaleDate | DATE | Date of the transaction |
| BranchID | INT | Branch where the sale occurred (Foreign Key) |

#### Table: SalesDetails

Stores products and quantities associated with each sale.

| Column | Data Type | Description |
|---|---|---|
| SalesDetailID | INT | Unique sales detail identifier (Primary Key) |
| SaleID | INT | Related sales transaction (Foreign Key) |
| ProductID | INT | Product sold (Foreign Key) |
| Quantity | INT | Number of units sold |
| UnitPrice | DECIMAL(10,2) | Selling price per unit |

#### Table: Inventory

Stores current stock levels for each product at each branch.

| Column | Data Type | Description |
|---|---|---|
| BranchID | INT | Related branch (Foreign Key) |
| ProductID | INT | Related product (Foreign Key) |
| OnHandQty | INT | Current quantity available |
| ReorderLevel | INT | Minimum stock threshold |

Primary Key: BranchID + ProductID

#### Table: Returns

Stores customer product return information.

| Column | Data Type | Description |
|---|---|---|
| ReturnID | INT | Unique return identifier (Primary Key) |
| SalesDetailID | INT | Original sales detail record (Foreign Key) |
| ReturnDate | DATE | Date the product was returned |
| QuantityReturned | INT | Number of units returned |
| ReturnReason | VARCHAR(255) | Reason for the return |

### 3. Database Relationships

- One branch can have many sales transactions.
- One sale can contain multiple products.
- One product can appear in many sales details.
- Each branch can hold stock of multiple products.
- Each product can be stocked at multiple branches.
- A sales detail can have multiple return records.

### 4. Key Database Concepts

**Primary Key:** Uniquely identifies each record in a table.

**Foreign Key:** Connects related tables and maintains referential integrity.

**Composite Primary Key:** Uses multiple columns together to uniquely identify a record.

### 5. Reporting Measures

| Measure | Calculation |
|---|---|
| Total Revenue | Quantity × Unit Price |
| Total Units Sold | Sum of sales quantities |
| Total Transactions | Count of unique SaleID values |
| Total Units Returned | Sum of returned quantities |
| Return Rate | Returned units ÷ Sold units × 100 |
| Low Stock | OnHandQty <= ReorderLevel |

### 6. Data Source

All records used in this portfolio project are fictional sample data created for learning, SQL development and BI reporting.
