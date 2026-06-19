-- ============================================================
-- Retail Sales Pipeline — DDL Scripts
-- Database: RetailSalesDB
-- Author: Shrey Parmar
-- ============================================================

-- ────────────────────────────────────────────────────────────
-- Drop existing tables (safe re-run)
-- ────────────────────────────────────────────────────────────
DROP TABLE IF EXISTS dbo.Sales;
DROP TABLE IF EXISTS dbo.Customer;
DROP TABLE IF EXISTS dbo.Product;

-- ────────────────────────────────────────────────────────────
-- 1. Customer Table (SCD Type 2)
--    Preserves full history of customer attribute changes.
--    SurrogateKey: auto-generated PK per version
--    IsActive:     1 = current record, 0 = historical
--    HashCol:      MD5 hash of non-key columns for change detection
-- ────────────────────────────────────────────────────────────
CREATE TABLE dbo.Customer (
    SurrogateKey    INT IDENTITY(1,1)   NOT NULL,
    CustomerID      INT                 NOT NULL,
    CustomerName    NVARCHAR(100)       NULL,
    Email           NVARCHAR(100)       NULL,
    Phone           NVARCHAR(50)        NULL,
    City            NVARCHAR(50)        NULL,
    Country         NVARCHAR(50)        NULL,
    IsActive        BIT                 NOT NULL DEFAULT 1,
    CreatedDate     DATETIME            NOT NULL,
    CreatedBy       NVARCHAR(100)       NOT NULL,
    UpdatedDate     DATETIME            NULL,
    UpdatedBy       NVARCHAR(100)       NULL,
    HashCol         NVARCHAR(100)       NOT NULL,
    CONSTRAINT PK_Customer PRIMARY KEY (SurrogateKey)
);

-- Index for fast lookup by business key
CREATE INDEX IX_Customer_CustomerID ON dbo.Customer (CustomerID);
CREATE INDEX IX_Customer_IsActive   ON dbo.Customer (CustomerID, IsActive);

-- ────────────────────────────────────────────────────────────
-- 2. Product Table (SCD Type 1)
--    Overwrites existing record when attributes change.
--    No history maintained — always reflects current state.
--    HashCol: MD5 hash used to detect changes efficiently.
-- ────────────────────────────────────────────────────────────
CREATE TABLE dbo.Product (
    ProductID       INT                 NOT NULL,
    ProductName     NVARCHAR(100)       NULL,
    Category        NVARCHAR(50)        NULL,
    Price           DECIMAL(10,2)       NULL,
    StockQuantity   INT                 NULL,
    HashCol         NVARCHAR(100)       NOT NULL,
    CONSTRAINT PK_Product PRIMARY KEY (ProductID)
);

-- ────────────────────────────────────────────────────────────
-- 3. Sales Table (Fact Table)
--    Immutable transaction records.
--    5 records rejected at Silver layer due to null FK values.
--    Nullable FKs reflect source data quality constraints.
-- ────────────────────────────────────────────────────────────
CREATE TABLE dbo.Sales (
    SaleID          INT                 NOT NULL,
    CustomerID      INT                 NULL,  -- nullable: some source records have null CustomerID
    ProductID       INT                 NULL,  -- nullable: some source records have null ProductID
    SaleDate        DATE                NULL,
    Quantity        INT                 NULL,
    TotalAmount     DECIMAL(10,2)       NULL,
    CONSTRAINT PK_Sales PRIMARY KEY (SaleID)
);

-- ────────────────────────────────────────────────────────────
-- Verify tables created
-- ────────────────────────────────────────────────────────────
SELECT 
    TABLE_NAME,
    TABLE_TYPE
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'dbo'
ORDER BY TABLE_NAME;
