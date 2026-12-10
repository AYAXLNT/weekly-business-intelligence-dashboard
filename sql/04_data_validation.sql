
/*
Project: Weekly Business Intelligence Dashboard
File: 04_data_validation.sql
Purpose: Validate retail business data quality
*/

USE WeeklyBusinessIntelligence;
GO

-- =========================================
-- 1. CHECK FOR MISSING BRANCH INFORMATION
-- =========================================

SELECT *
FROM dbo.Branches
WHERE BranchName IS NULL
   OR City IS NULL;
GO

-- =========================================
-- 2. CHECK FOR MISSING PRODUCT INFORMATION
-- =========================================

SELECT *
FROM dbo.Products
WHERE ProductName IS NULL
   OR Category IS NULL;
GO

-- =========================================
-- 3. CHECK FOR INVALID SALES RECORDS
-- =========================================

SELECT *
FROM dbo.Sales
WHERE SaleDate IS NULL
   OR BranchID IS NULL;
GO

-- =========================================
-- 4. CHECK INVALID SALES DETAILS
-- =========================================

SELECT *
FROM dbo.SalesDetails
WHERE Quantity <= 0
   OR UnitPrice < 0
   OR SaleID IS NULL
   OR ProductID IS NULL;
GO

-- =========================================
-- 5. CHECK INVENTORY VALUES
-- =========================================

SELECT *
FROM dbo.Inventory
WHERE OnHandQty < 0
   OR ReorderLevel < 0;
GO

-- =========================================
-- 6. CHECK RETURNS EXCEEDING SOLD QUANTITY
-- =========================================

SELECT
    r.ReturnID,
    r.SalesDetailID,
    r.QuantityReturned,
    sd.Quantity AS QuantitySold
FROM dbo.Returns r
INNER JOIN dbo.SalesDetails sd
    ON r.SalesDetailID = sd.SalesDetailID
WHERE r.QuantityReturned > sd.Quantity;
GO

-- =========================================
-- 7. CHECK RETURNS DATED BEFORE THE SALE
-- =========================================

SELECT
    r.ReturnID,
    r.ReturnDate,
    s.SaleDate
FROM dbo.Returns r
INNER JOIN dbo.SalesDetails sd
    ON r.SalesDetailID = sd.SalesDetailID
INNER JOIN dbo.Sales s
    ON sd.SaleID = s.SaleID
WHERE r.ReturnDate < s.SaleDate;
GO

-- =========================================
-- 8. CHECK RETURNS DATED IN THE FUTURE
-- =========================================

SELECT *
FROM dbo.Returns
WHERE ReturnDate > CAST(GETDATE() AS DATE);
GO

PRINT 'Data validation checks completed.';
GO
