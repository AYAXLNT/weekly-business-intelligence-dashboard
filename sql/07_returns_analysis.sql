
/*
Project: Weekly Business Intelligence Dashboard
File: 07_returns_analysis.sql
Purpose: Analyse customer returns and return patterns
*/

USE WeeklyBusinessIntelligence;
GO

-- =========================================
-- 1. WEEKLY RETURNS SUMMARY
-- =========================================

DECLARE @Today DATE = CAST(GETDATE() AS DATE);

DECLARE @WeekStart DATE =
    DATEADD(
        DAY,
        -(DATEDIFF(DAY, '19000101', @Today) % 7),
        @Today
    );

DECLARE @WeekEnd DATE = DATEADD(DAY, 1, @Today);

SELECT
    COUNT(DISTINCT r.ReturnID) AS TotalReturnRecords,
    SUM(r.QuantityReturned) AS TotalUnitsReturned
FROM dbo.Returns r
WHERE r.ReturnDate >= @WeekStart
  AND r.ReturnDate < @WeekEnd;

-- =========================================
-- 2. RETURNS BY PRODUCT
-- =========================================

SELECT
    p.ProductName,
    p.Category,
    SUM(r.QuantityReturned) AS TotalUnitsReturned,
    COUNT(DISTINCT r.ReturnID) AS ReturnRecords
FROM dbo.Returns r
INNER JOIN dbo.SalesDetails sd
    ON r.SalesDetailID = sd.SalesDetailID
INNER JOIN dbo.Products p
    ON sd.ProductID = p.ProductID
GROUP BY
    p.ProductName,
    p.Category
ORDER BY TotalUnitsReturned DESC;

-- =========================================
-- 3. RETURNS BY BRANCH
-- =========================================

SELECT
    b.BranchName,
    SUM(r.QuantityReturned) AS TotalUnitsReturned,
    COUNT(DISTINCT r.ReturnID) AS ReturnRecords
FROM dbo.Returns r
INNER JOIN dbo.SalesDetails sd
    ON r.SalesDetailID = sd.SalesDetailID
INNER JOIN dbo.Sales s
    ON sd.SaleID = s.SaleID
INNER JOIN dbo.Branches b
    ON s.BranchID = b.BranchID
GROUP BY b.BranchName
ORDER BY TotalUnitsReturned DESC;

-- =========================================
-- 4. ANALYSE REASONS FOR RETURNS
-- =========================================

SELECT
    ReturnReason,
    COUNT(*) AS TotalReturnRecords,
    SUM(QuantityReturned) AS TotalUnitsReturned
FROM dbo.Returns
GROUP BY ReturnReason
ORDER BY TotalReturnRecords DESC;

-- =========================================
-- 5. CALCULATE ALL-TIME RETURN RATE
-- =========================================

SELECT
    p.ProductName,
    SUM(sd.Quantity) AS TotalUnitsSold,
    COALESCE(SUM(r.ReturnedQty), 0) AS TotalUnitsReturned,
    CAST(
        COALESCE(SUM(r.ReturnedQty), 0) * 100.0
        / NULLIF(SUM(sd.Quantity), 0)
        AS DECIMAL(10,2)
    ) AS ReturnRatePercentage
FROM dbo.SalesDetails sd
INNER JOIN dbo.Products p
    ON sd.ProductID = p.ProductID
LEFT JOIN
(
    SELECT
        SalesDetailID,
        SUM(QuantityReturned) AS ReturnedQty
    FROM dbo.Returns
    GROUP BY SalesDetailID
) r
    ON sd.SalesDetailID = r.SalesDetailID
GROUP BY p.ProductName
ORDER BY ReturnRatePercentage DESC;

-- =========================================
-- 6. RETURN DETAILS FOR INVESTIGATION
-- =========================================

SELECT
    r.ReturnID,
    r.ReturnDate,
    b.BranchName,
    p.ProductName,
    sd.Quantity AS OriginalQuantitySold,
    r.QuantityReturned,
    r.ReturnReason
FROM dbo.Returns r
INNER JOIN dbo.SalesDetails sd
    ON r.SalesDetailID = sd.SalesDetailID
INNER JOIN dbo.Sales s
    ON sd.SaleID = s.SaleID
INNER JOIN dbo.Branches b
    ON s.BranchID = b.BranchID
INNER JOIN dbo.Products p
    ON sd.ProductID = p.ProductID
ORDER BY r.ReturnDate DESC;

PRINT 'Returns analysis completed.';
GO
