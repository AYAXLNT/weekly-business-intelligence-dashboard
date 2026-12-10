
/*
Project: Weekly Business Intelligence Dashboard
File: 03_insert_sample_data.sql
Purpose: Populate the database with fictional retail data

IMPORTANT:
Run this script once against a newly created database.
*/

USE WeeklyBusinessIntelligence;
GO

-- =========================================
-- 1. INSERT BRANCHES
-- =========================================

INSERT INTO dbo.Branches (BranchName, City)
VALUES
('Cape Town Central', 'Cape Town'),
('Johannesburg North', 'Johannesburg'),
('Durban Central', 'Durban'),
('Port Elizabeth Mall', 'Gqeberha'),
('East London Branch', 'East London');
GO

-- =========================================
-- 2. INSERT PRODUCTS
-- =========================================

INSERT INTO dbo.Products (ProductName, Category)
VALUES
('Laptop', 'Electronics'),
('Smartphone', 'Electronics'),
('Headphones', 'Electronics'),
('Keyboard', 'Accessories'),
('Mouse', 'Accessories'),
('Monitor', 'Electronics'),
('Office Chair', 'Furniture'),
('Office Desk', 'Furniture'),
('Printer', 'Electronics'),
('USB Cable', 'Accessories'),
('Coffee Maker', 'Appliances'),
('Microwave', 'Appliances'),
('Blender', 'Appliances'),
('Notebook', 'Stationery'),
('Printer Paper', 'Stationery');
GO

-- =========================================
-- 3. GENERATE 100 SALES TRANSACTIONS
-- =========================================

;WITH SalesNumbers AS
(
    SELECT TOP (100)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS SaleNumber
    FROM sys.all_objects a
    CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.Sales (SaleDate, BranchID)
SELECT
    DATEADD(DAY, -(SaleNumber % 35), CAST(GETDATE() AS DATE)),
    ((SaleNumber - 1) % 5) + 1
FROM SalesNumbers;
GO

-- =========================================
-- 4. INSERT 200 SALES DETAIL RECORDS
-- =========================================

INSERT INTO dbo.SalesDetails
(
    SaleID,
    ProductID,
    Quantity,
    UnitPrice
)
SELECT
    s.SaleID,
    ((s.SaleID + v.LineNumber - 1) % 15) + 1,
    ((s.SaleID + v.LineNumber) % 4) + 1,
    CAST(
        100 + (((s.SaleID + v.LineNumber - 1) % 15) * 50)
        AS DECIMAL(10,2)
    )
FROM dbo.Sales s
CROSS JOIN
(
    VALUES (1), (2)
) v(LineNumber);
GO

-- =========================================
-- 5. INSERT 75 INVENTORY RECORDS
-- =========================================

INSERT INTO dbo.Inventory
(
    BranchID,
    ProductID,
    OnHandQty,
    ReorderLevel
)
SELECT
    b.BranchID,
    p.ProductID,
    ((b.BranchID * p.ProductID) % 50) + 1,
    15
FROM dbo.Branches b
CROSS JOIN dbo.Products p;
GO

-- =========================================
-- 6. INSERT 15 PRODUCT RETURNS
-- =========================================

INSERT INTO dbo.Returns
(
    SalesDetailID,
    ReturnDate,
    QuantityReturned,
    ReturnReason
)
SELECT
    sd.SalesDetailID,
    DATEADD(DAY, 2, s.SaleDate),
    1,
    CASE
        WHEN sd.SalesDetailID % 3 = 0
            THEN 'Damaged product'
        WHEN sd.SalesDetailID % 3 = 1
            THEN 'Incorrect item'
        ELSE 'Customer changed mind'
    END
FROM dbo.SalesDetails sd
INNER JOIN dbo.Sales s
    ON sd.SaleID = s.SaleID
WHERE sd.SalesDetailID <= 15;
GO

-- =========================================
-- 7. CONFIRM DATA INSERTION
-- =========================================

SELECT 'Branches' AS TableName, COUNT(*) AS TotalRecords
FROM dbo.Branches

UNION ALL

SELECT 'Products', COUNT(*)
FROM dbo.Products

UNION ALL

SELECT 'Sales', COUNT(*)
FROM dbo.Sales

UNION ALL

SELECT 'SalesDetails', COUNT(*)
FROM dbo.SalesDetails

UNION ALL

SELECT 'Inventory', COUNT(*)
FROM dbo.Inventory

UNION ALL

SELECT 'Returns', COUNT(*)
FROM dbo.Returns;
GO

PRINT 'Sample retail data inserted successfully.';
GO
