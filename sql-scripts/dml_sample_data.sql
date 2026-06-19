-- ============================================================
-- Retail Sales Pipeline — DML Sample Data Scripts
-- Database: RetailSalesDB
-- Author: Shrey Parmar
-- Note: This script inserts representative sample rows for
--       testing and validation purposes only.
-- ============================================================

-- ────────────────────────────────────────────────────────────
-- 1. Sample Customer Data (SCD Type 2)
--    Includes both active (IsActive=1) and 
--    historical (IsActive=0) versions to demonstrate SCD2
-- ────────────────────────────────────────────────────────────
INSERT INTO dbo.Customer 
    (CustomerID, CustomerName, Email, Phone, City, Country, IsActive, CreatedDate, CreatedBy, UpdatedDate, UpdatedBy, HashCol)
VALUES
-- Active records (current version)
(1,  'Samantha Ferrell',   'tproctor@yahoo.com',           '(824)288-2875',         'Dallas',        'Germany',   1, '2026-06-15 05:00:00', 'ADF_PL_Silver_To_Gold', NULL, NULL, '070fdebf34c8a8c8e17557ee0bd54a4c'),
(2,  'Nichole Atkins',     NULL,                           NULL,                     'Los Angeles',   'Brazil',    1, '2026-06-15 05:00:00', 'ADF_PL_Silver_To_Gold', NULL, NULL, 'b4f2c1d3e5a7b9c0d2e4f6a8b0c2d4e6'),
(3,  'Edward Stone',       'micheal77@koch.com',           '(722)734-2706x59033',   'Chicago',       NULL,        1, '2026-06-15 05:00:00', 'ADF_PL_Silver_To_Gold', NULL, NULL, 'c5d3e2f1a0b9c8d7e6f5a4b3c2d1e0f9'),
(4,  'Alex Coleman',       'shortlisa@smith-webb.net',     NULL,                     'San Francisco', 'Canada',    1, '2026-06-15 05:00:00', 'ADF_PL_Silver_To_Gold', NULL, NULL, 'd6e4f3a2b1c0d9e8f7a6b5c4d3e2f1a0'),
(5,  'Margaret Turner',    'foxgabriella@chung.biz',       '+1-452-312-0028x222',   'Boston',        'Australia', 1, '2026-06-15 05:00:00', 'ADF_PL_Silver_To_Gold', NULL, NULL, 'e7f5a4b3c2d1e0f9a8b7c6d5e4f3a2b1'),

-- Historical record (demonstrates SCD Type 2 — old version of CustomerID 1)
(1,  'Samantha Ferrell',   'tproctor@yahoo.com',           '(824)288-2875',         'Austin',        'Germany',   0, '2026-06-14 23:24:11', 'ADF_PL_Silver_To_Gold', '2026-06-15 05:00:00', 'ADF_PL_Silver_To_Gold', 'test_changed_hash');

-- ────────────────────────────────────────────────────────────
-- 2. Sample Product Data (SCD Type 1)
-- ────────────────────────────────────────────────────────────
INSERT INTO dbo.Product 
    (ProductID, ProductName, Category, Price, StockQuantity, HashCol)
VALUES
(1,  'Low Ultra',        'Beauty',       NULL,    342, '13f6ccf4ef79f0ee46b1dac0c9845792'),
(2,  'Data Edition',     'Beauty',       706.47,  147, 'a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7'),
(3,  'Wife Plus',        'Electronics',  400.10,  393, 'b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8'),
(4,  'Everyone Max',     'Clothing',     765.73,  NULL,'c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9'),
(5,  'Reduce Edition',   'Clothing',     229.06,   14, 'd5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0'),
(6,  'Watch Plus',       NULL,           386.32,  324, 'e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1'),
(7,  'Out Pro',          'Clothing',     427.33,    7, 'f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2'),
(8,  'Never Edition',    'Furniture',    723.40,  362, 'a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d3'),
(9,  'Report Basic',     'Electronics',  943.22,   42, 'b9c0d1e2f3a4b5c6d7e8f9a0b1c2d3e4'),
(10, 'Energy Ultra',     'Electronics',  455.70,   98, 'c0d1e2f3a4b5c6d7e8f9a0b1c2d3e4f5');

-- ────────────────────────────────────────────────────────────
-- 3. Sample Sales Data (Fact Table)
--    Note: 5 records from source were rejected at Silver layer
--    due to null CustomerID or ProductID (SaleIDs: 2,8,13,18,22)
-- ────────────────────────────────────────────────────────────
INSERT INTO dbo.Sales 
    (SaleID, CustomerID, ProductID, SaleDate, Quantity, TotalAmount)
VALUES
(1,  57, 58, '2024-10-14', 3,    3828.83),
(3,  15, 38, '2023-12-12', 9,    662.37),
(4,   8, 59, '2023-09-24', NULL, NULL),
(5,  52, 41, '2024-01-23', 6,    914.63),
(6,  61,  3, '2024-10-29', 8,    2366.60),
(7,  21, 23, '2024-03-29', 7,    1272.67),
(9,  16, 45, '2024-08-31', 1,    1742.70),
(10, 15, 49, '2023-06-23', 8,    4432.85),
(11, 54,  9, '2024-07-17', 9,    4538.77),
(12, 28, 23, '2025-02-02', 8,    1810.96);

-- ────────────────────────────────────────────────────────────
-- Verification Queries
-- ────────────────────────────────────────────────────────────

-- Row counts
SELECT 'Customer' AS TableName, COUNT(*) AS RowCount FROM dbo.Customer
UNION ALL
SELECT 'Product',               COUNT(*)              FROM dbo.Product
UNION ALL
SELECT 'Sales',                 COUNT(*)              FROM dbo.Sales;

-- SCD Type 2 verification — CustomerID 1 should have 2 versions
SELECT CustomerID, CustomerName, City, IsActive, CreatedDate, UpdatedDate
FROM dbo.Customer
WHERE CustomerID = 1
ORDER BY CreatedDate;

-- Active customers only
SELECT COUNT(*) AS ActiveCustomers
FROM dbo.Customer
WHERE IsActive = 1;
