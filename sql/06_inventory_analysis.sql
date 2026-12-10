
/*
Project: Weekly Business Intelligence Dashboard
File: 06_inventory_analysis.sql
Purpose: Analyse stock levels and replenishment requirements
*/

USE WeeklyBusinessIntelligence;
GO

-- =========================================
-- 1. IDENTIFY PRODUCTS WITH LOW STOCK
-- AND DISPLAY THEIR STOCK STATUS
-- =========================================

SELECT
    b.BranchID,
    b.BranchName,
    p.ProductID,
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
ORDER BY
    CASE
        WHEN i.OnHandQty = 0 THEN 1
        WHEN i.OnHandQty <= i.ReorderLevel THEN 2
        ELSE 3
    END,
    i.OnHandQty ASC;

-- =========================================
-- 2. STOCK POSITION BY BRANCH
-- =========================================

SELECT
    b.BranchID,
    b.BranchName,
    SUM(i.OnHandQty) AS TotalUnitsInStock,
    COUNT(*) AS ProductsTracked,
    SUM(
        CASE
            WHEN i.OnHandQty <= i.ReorderLevel THEN 1
            ELSE 0
        END
    ) AS ProductsNeedingReorder,
    SUM(
        CASE
            WHEN i.OnHandQty = 0 THEN 1
            ELSE 0
        END
    ) AS OutOfStockProducts
FROM dbo.Inventory i
INNER JOIN dbo.Branches b
    ON i.BranchID = b.BranchID
GROUP BY
    b.BranchID,
    b.BranchName
ORDER BY ProductsNeedingReorder DESC;

-- =========================================
-- 3. PRODUCT STOCK POSITION ACROSS BRANCHES
-- =========================================

SELECT
    p.ProductID,
    p.ProductName,
    p.Category,
    SUM(i.OnHandQty) AS TotalStockAvailable,
    SUM(i.ReorderLevel) AS TotalReorderThreshold,
    COUNT(DISTINCT i.BranchID) AS BranchesStockingProduct
FROM dbo.Inventory i
INNER JOIN dbo.Products p
    ON i.ProductID = p.ProductID
GROUP BY
    p.ProductID,
    p.ProductName,
    p.Category
ORDER BY TotalStockAvailable ASC;

-- =========================================
-- 4. ESTIMATE MINIMUM REPLENISHMENT QUANTITY
-- TO REACH THE REORDER LEVEL
-- =========================================

SELECT
    b.BranchID,
    b.BranchName,
    p.ProductID,
    p.ProductName,
    i.OnHandQty,
    i.ReorderLevel,
    i.ReorderLevel - i.OnHandQty
        AS MinimumReplenishmentQty
FROM dbo.Inventory i
INNER JOIN dbo.Branches b
    ON i.BranchID = b.BranchID
INNER JOIN dbo.Products p
    ON i.ProductID = p.ProductID
WHERE i.OnHandQty < i.ReorderLevel
ORDER BY
    MinimumReplenishmentQty DESC;

-- =========================================
-- 5. INVENTORY SUMMARY
-- =========================================

SELECT
    COUNT(*) AS TotalBranchProductRecords,
    COALESCE(SUM(i.OnHandQty), 0)
        AS TotalUnitsInInventory,
    COALESCE(
        SUM(
            CASE
                WHEN i.OnHandQty <= i.ReorderLevel
                    THEN 1
                ELSE 0
            END
        ), 0
    ) AS LowStockRecords,
    COALESCE(
        SUM(
            CASE
                WHEN i.OnHandQty = 0
                    THEN 1
                ELSE 0
            END
        ), 0
    ) AS OutOfStockRecords
FROM dbo.Inventory i;

PRINT 'Inventory analysis completed successfully.';
GO
