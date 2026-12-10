
/*
Project: Weekly Business Intelligence Dashboard
File: 02_create_tables.sql
Purpose: Create the retail business data tables
*/

USE WeeklyBusinessIntelligence;
GO

-- 1. Branches
CREATE TABLE dbo.Branches
(
    BranchID INT IDENTITY(1,1) PRIMARY KEY,
    BranchName VARCHAR(100) NOT NULL,
    City VARCHAR(100) NOT NULL
);
GO

-- 2. Products
CREATE TABLE dbo.Products
(
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    ProductName VARCHAR(150) NOT NULL,
    Category VARCHAR(100) NOT NULL
);
GO

-- 3. Sales
CREATE TABLE dbo.Sales
(
    SaleID INT IDENTITY(1,1) PRIMARY KEY,
    SaleDate DATE NOT NULL,
    BranchID INT NOT NULL,

    CONSTRAINT FK_Sales_Branches
        FOREIGN KEY (BranchID)
        REFERENCES dbo.Branches(BranchID)
);
GO

-- 4. Sales Details
CREATE TABLE dbo.SalesDetails
(
    SalesDetailID INT IDENTITY(1,1) PRIMARY KEY,
    SaleID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,

    CONSTRAINT FK_SalesDetails_Sales
        FOREIGN KEY (SaleID)
        REFERENCES dbo.Sales(SaleID),

    CONSTRAINT FK_SalesDetails_Products
        FOREIGN KEY (ProductID)
        REFERENCES dbo.Products(ProductID),

    CONSTRAINT CK_SalesDetails_Quantity
        CHECK (Quantity > 0),

    CONSTRAINT CK_SalesDetails_UnitPrice
        CHECK (UnitPrice >= 0)
);
GO

-- 5. Inventory
CREATE TABLE dbo.Inventory
(
    BranchID INT NOT NULL,
    ProductID INT NOT NULL,
    OnHandQty INT NOT NULL,
    ReorderLevel INT NOT NULL,

    CONSTRAINT PK_Inventory
        PRIMARY KEY (BranchID, ProductID),

    CONSTRAINT FK_Inventory_Branches
        FOREIGN KEY (BranchID)
        REFERENCES dbo.Branches(BranchID),

    CONSTRAINT FK_Inventory_Products
        FOREIGN KEY (ProductID)
        REFERENCES dbo.Products(ProductID),

    CONSTRAINT CK_Inventory_OnHandQty
        CHECK (OnHandQty >= 0),

    CONSTRAINT CK_Inventory_ReorderLevel
        CHECK (ReorderLevel >= 0)
);
GO

-- 6. Returns
CREATE TABLE dbo.Returns
(
    ReturnID INT IDENTITY(1,1) PRIMARY KEY,
    SalesDetailID INT NOT NULL,
    ReturnDate DATE NOT NULL,
    QuantityReturned INT NOT NULL,
    ReturnReason VARCHAR(255),

    CONSTRAINT FK_Returns_SalesDetails
        FOREIGN KEY (SalesDetailID)
        REFERENCES dbo.SalesDetails(SalesDetailID),

    CONSTRAINT CK_Returns_Quantity
        CHECK (QuantityReturned > 0)
);
GO

PRINT 'All six project tables created successfully.';
GO
