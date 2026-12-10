
/*
Project: Weekly Business Intelligence Dashboard
File: 08_stored_procedures.sql
Purpose: Create reusable BI reporting procedures
*/

USE WeeklyBusinessIntelligence;
GO

-- =========================================
-- 1. WEEKLY SALES SUMMARY
-- =========================================

CREATE OR ALTER PROCEDURE dbo.usp_WeeklySalesSummary
    @StartDate DATE,
    @EndDate DATE
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        COUNT(DISTINCT s.SaleID) AS TotalTransactions,
        SUM(sd.Quantity) AS TotalUnitsSold,
        SUM(sd.Quantity * sd.UnitPrice) AS TotalRevenue,
        COUNT(DISTINCT s.BranchID) AS ActiveBranches
    FROM dbo.Sales s
    INNER JOIN dbo.SalesDetails sd
        ON s.SaleID = sd.SaleID
    WHERE s.SaleDate >= @StartDate
      AND s.SaleDate < @EndDate;
END;
GO

-- =========================================
-- 2. INVENTORY REPLENISHMENT REPORT
-- =========================================

CREATE OR ALTER PROCEDURE dbo.usp_InventoryReorderReport
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        b.BranchName,
        p.ProductName,
        i.OnHandQty,
        i.ReorderLevel,
        i.ReorderLevel - i.OnHandQty
            AS ReplenishmentQty
    FROM dbo.Inventory i
    INNER JOIN dbo.Branches b
        ON i.BranchID = b.BranchID
    INNER JOIN dbo.Products p
        ON i.ProductID = p.ProductID
    WHERE i.OnHandQty <= i.ReorderLevel
    ORDER BY ReplenishmentQty DESC;
END;
GO

-- =========================================
-- 3. RETURNS BY REASON
-- =========================================

CREATE OR ALTER PROCEDURE dbo.usp_ReturnsByReason
    @StartDate DATE,
    @EndDate DATE
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        ReturnReason,
        COUNT(*) AS TotalReturnRecords,
        SUM(QuantityReturned) AS TotalUnitsReturned
    FROM dbo.Returns
    WHERE ReturnDate >= @StartDate
      AND ReturnDate < @EndDate
    GROUP BY ReturnReason
    ORDER BY TotalReturnRecords DESC;
END;
GO

PRINT 'Three BI reporting procedures created successfully.';
GO
