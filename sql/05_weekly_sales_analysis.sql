
/*
Project: Weekly Business Intelligence Dashboard
File: 05_weekly_sales_analysis.sql
Purpose: Analyse weekly retail sales performance
*/

USE WeeklyBusinessIntelligence;
GO

-- =========================================
-- 1. DEFINE THE REPORTING PERIOD
-- Current week: Monday to today (inclusive)
-- =========================================

DECLARE @Today DATE = CAST(GETDATE() AS DATE);

DECLARE @WeekStart DATE =
    DATEADD(
        DAY,
        -(DATEDIFF(DAY, '19000101', @Today) % 7),
        @Today
    );

DECLARE @WeekEnd DATE = DATEADD(DAY, 1, @Today);

-- =========================================
-- 2. WEEKLY BUSINESS PERFORMANCE SUMMARY
-- =========================================

SELECT
    @WeekStart AS ReportStartDate,
    @Today AS ReportEndDate,
    COUNT(DISTINCT s.SaleID) AS TotalTransactions,
    COALESCE(SUM(sd.Quantity), 0) AS TotalUnitsSold,
    COALESCE(
        SUM(sd.Quantity * sd.UnitPrice), 0
    ) AS TotalRevenue,
    COUNT(DISTINCT s.BranchID) AS ActiveBranches
FROM dbo.Sales s
INNER JOIN dbo.SalesDetails sd
    ON s.SaleID = sd.SaleID
WHERE s.SaleDate >= @WeekStart
  AND s.SaleDate < @WeekEnd;

-- =========================================
-- 3. SALES PERFORMANCE BY BRANCH
-- =========================================

SELECT
    b.BranchID,
    b.BranchName,
    COUNT(DISTINCT s.SaleID) AS TotalTransactions,
    COALESCE(SUM(sd.Quantity), 0) AS UnitsSold,
    COALESCE(
        SUM(sd.Quantity * sd.UnitPrice), 0
    ) AS TotalRevenue
FROM dbo.Sales s
INNER JOIN dbo.SalesDetails sd
    ON s.SaleID = sd.SaleID
INNER JOIN dbo.Branches b
    ON s.BranchID = b.BranchID
WHERE s.SaleDate >= @WeekStart
  AND s.SaleDate < @WeekEnd
GROUP BY
    b.BranchID,
    b.BranchName
ORDER BY TotalRevenue DESC;

-- =========================================
-- 4. DAILY SALES PERFORMANCE
-- =========================================

SELECT
    s.SaleDate,
    COUNT(DISTINCT s.SaleID) AS TotalTransactions,
    COALESCE(SUM(sd.Quantity), 0) AS UnitsSold,
    COALESCE(
        SUM(sd.Quantity * sd.UnitPrice), 0
    ) AS DailyRevenue
FROM dbo.Sales s
INNER JOIN dbo.SalesDetails sd
    ON s.SaleID = sd.SaleID
WHERE s.SaleDate >= @WeekStart
  AND s.SaleDate < @WeekEnd
GROUP BY s.SaleDate
ORDER BY s.SaleDate;

-- =========================================
-- 5. TOP 10 BEST-SELLING PRODUCTS
-- =========================================

SELECT TOP 10
    p.ProductID,
    p.ProductName,
    p.Category,
    SUM(sd.Quantity) AS TotalUnitsSold,
    SUM(sd.Quantity * sd.UnitPrice) AS TotalRevenue
FROM dbo.Sales s
INNER JOIN dbo.SalesDetails sd
    ON s.SaleID = sd.SaleID
INNER JOIN dbo.Products p
    ON sd.ProductID = p.ProductID
WHERE s.SaleDate >= @WeekStart
  AND s.SaleDate < @WeekEnd
GROUP BY
    p.ProductID,
    p.ProductName,
    p.Category
ORDER BY
    TotalUnitsSold DESC,
    TotalRevenue DESC;

-- =========================================
-- 6. SALES PERFORMANCE BY CATEGORY
-- =========================================

SELECT
    p.Category,
    SUM(sd.Quantity) AS UnitsSold,
    SUM(sd.Quantity * sd.UnitPrice) AS TotalRevenue
FROM dbo.Sales s
INNER JOIN dbo.SalesDetails sd
    ON s.SaleID = sd.SaleID
INNER JOIN dbo.Products p
    ON sd.ProductID = p.ProductID
WHERE s.SaleDate >= @WeekStart
  AND s.SaleDate < @WeekEnd
GROUP BY p.Category
ORDER BY TotalRevenue DESC;

-- =========================================
-- 7. DISPLAY REPORTING PERIOD
-- =========================================

SELECT
    @WeekStart AS ReportStartDate,
    @Today AS ReportEndDate,
    'Monday to Today' AS ReportingPeriod,
    'Weekly Sales Performance Report' AS ReportName;

GO

PRINT 'Weekly sales analysis completed successfully.';
GO
