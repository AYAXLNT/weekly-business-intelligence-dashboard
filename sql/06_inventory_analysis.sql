
/*
Project: Weekly Business Intelligence Dashboard
File: 06_inventory_analysis.sql
Purpose: Analyse stock levels and replenishment requirements
*/

USE WeeklyBusinessIntelligence;
GO

-- =========================================
-- 1. IDENTIFY PRODUCTS WITH LOW STOCK
-- =========================================

SELECT
    b.BranchName,
    p.ProductName,
    p.Category,
    i.OnHandQty,
    i.ReorderLevel,
    CASE
        WHEN i.OnHandQty = 0 THEN 'Out of Stock'
        WHEN i.OnHandQty <= i.ReorderLevel THEN 'Low Stock'
        ELSE 'Available'
    END AS StockStatus
FROM dbo.Inventory i
INNER JOIN dbo.Branches b
    ON i.BranchID = b.BranchID
INNER JOIN dbo.Products p
    ON i.ProductID = p.ProductID
WHERE i.OnHandQty <= i.ReorderLevel
ORDER BY i.OnHandQty ASC;

-- =========================================
-- 2. STOCK POSITION BY BRANCH
-- =========================================

SELECT
    b.BranchName,
    SUM(i.OnHandQty) AS TotalUnitsInStock,
    COUNT(*) AS ProductsTracked,
    SUM(
        CASE
            WHEN i.OnHandQty <= i.ReorderLevel THEN 1
            ELSE 0
        END
    ) AS ProductsNeedingReorder
FROM dbo.Inventory i
INNER JOIN dbo.Branches b
    ON i.BranchID = b.BranchID
GROUP BY b.BranchName
ORDER BY ProductsNeedingReorder DESC;

-- =========================================
-- 3. PRODUCT STOCK POSITION
-- =========================================

SELECT
    p.ProductName,
    p.Category,
    SUM(i.OnHandQty) AS TotalStockAvailable,
    SUM(i.ReorderLevel) AS TotalReorderThreshold
FROM dbo.Inventory i
INNER JOIN dbo.Products p
    ON i.ProductID = p.ProductID
GROUP BY
    p.ProductName,
    p.Category
ORDER BY TotalStockAvailable ASC;

-- =========================================
-- 4. ESTIMATE REPLENISHMENT QUANTITY
-- =========================================

SELECT
    b.BranchName,
    p.ProductName,
    i.OnHandQty,
    i.ReorderLevel,
    CASE
        WHEN i.OnHandQty < i.ReorderLevel
            THEN i.ReorderLevel - i.OnHandQty
        ELSE 0
    END AS MinimumReplenishmentQty
FROM dbo.Inventory i
INNER JOIN dbo.Branches b
    ON i.BranchID = b.BranchID
INNER JOIN dbo.Products p
    ON i.ProductID = p.ProductID
WHERE i.OnHandQty <= i.ReorderLevel
ORDER BY MinimumReplenishmentQty DESC;

-- =========================================
-- 5. INVENTORY SUMMARY
-- =========================================

SELECT
    COUNT(*) AS TotalBranchProductRecords,
    SUM(i.OnHandQty) AS TotalUnitsInInventory,
    SUM(
        CASE
            WHEN i.OnHandQty <= i.ReorderLevel THEN 1
            ELSE 0
        END
    ) AS LowStockRecords,
    SUM(
        CASE
            WHEN i.OnHandQty = 0 THEN 1
            ELSE 0
        END
    ) AS OutOfStockRecords
FROM dbo.Inventory i;

PRINT 'Inventory analysis completed.';
GO
