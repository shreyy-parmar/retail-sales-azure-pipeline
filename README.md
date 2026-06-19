# 🏪 Retail Sales Data Pipeline — Azure Data Engineering

[![Azure](https://img.shields.io/badge/Azure-Data%20Factory-0078D4?logo=microsoft-azure)](https://azure.microsoft.com)
[![Architecture](https://img.shields.io/badge/Architecture-Medallion-gold)](https://docs.microsoft.com/azure/databricks/lakehouse/medallion)
[![SCD](https://img.shields.io/badge/SCD-Type%201%20%26%202-green)]()
[![Author](https://img.shields.io/badge/Author-Shrey%20Parmar-blue)]()

End-to-end retail sales data pipeline built on **Microsoft Azure** following **Medallion Architecture** (Bronze → Silver → Gold). Built by **Shrey Parmar**.

---

## 📐 Architecture

![Architecture Diagram](architecture/architecture_diagram.png)

---

## 🏗️ Tech Stack

| Service | Purpose |
|---|---|
| **Azure Data Factory (ADF)** | Pipeline orchestration, Data Flows, transformations |
| **Azure Data Lake Storage Gen2** | Bronze (raw) and Silver (cleaned) layer storage |
| **Azure SQL Database** | Gold layer — business-ready curated data store |
| **Azure Key Vault** | Centralized secret management — zero hardcoded credentials |
| **Power BI Desktop** | Data visualization and dashboards (optional) |

---

## 📂 Medallion Layers

### 🥉 Bronze — Raw Ingestion
- Source data uploaded as-is from Kaggle to ADLS Gen2
- No transformations, no schema changes
- Formats: CSV and JSON
- Triggered via: **Scheduled Trigger**

### 🥈 Silver — Cleanse & Transform
- ADF Data Flows apply 11+ validation rules
- Output strictly in **Parquet format**
- Rejected rows written to `silver/rejected/` for audit trail
- Triggered via: **Event Trigger** (blob created in bronze/)

### 🥇 Gold — Business Ready
- SCD Type 1 (Product) and SCD Type 2 (Customer) applied
- Final data loaded into **Azure SQL Database**
- Triggered as: **continuation of Silver pipeline via PL_Master**

---

## 📊 Source Data

| File | Format | Records | Notes |
|---|---|---|---|
| `customers_sample.csv` | CSV | 80 rows | Customer master data |
| `products_sample.csv` | CSV | 80 rows | Product catalog |
| `sales_sample.json` | JSON Array | 30 rows | Sales transactions |

---

## ✅ Key Features

### Data Validations
- Null primary key detection → row rejected
- Zero primary key detection → row rejected
- Null foreign key (CustomerID, ProductID in Sales) → row rejected
- `None` string values → converted to NULL
- Float ID columns (`1.0`) → cast to integer
- Duplicate records → deduplicated via Aggregate transform
- MD5 hash-based change detection for SCD

### SCD Implementation
- **SCD Type 2 (Customer)** — full history preserved with `IsActive`, `CreatedDate`, `UpdatedDate`, `CreatedBy`, `UpdatedBy`, `HashCol`, `SurrogateKey`
- **SCD Type 1 (Product)** — current values overwritten on change, `HashCol` used for efficient detection

### Security
- All credentials managed via **Azure Key Vault**
- ADF uses **Managed Identity** authentication — no passwords in pipeline JSON
- `LS_AzureSQLDB` references `sqldb-password` secret from Key Vault
- `LS_ADLS` references `adls-storage-key` secret from Key Vault

---

## 🚀 Pipeline Flow

```
Kaggle (source)
    ↓ manual upload
ADLS Gen2 — bronze/
    ↓ Event Trigger → PL_Bronze_To_Silver
ADLS Gen2 — silver/ (Parquet)
    ↓ Execute Pipeline → PL_Silver_To_Gold
Azure SQL Database — RetailSalesDB
    ↓
Power BI Desktop (optional)
```

### Master Pipeline (PL_Master)
```
EP_Bronze_To_Silver →(on success)→ EP_Silver_To_Gold
```

---

## 📁 Repository Structure

```
retail-sales-azure-pipeline/
├── sql-scripts/
│   ├── ddl_create_tables.sql          ← Table schema creation scripts
│   └── dml_sample_data.sql            ← Sample data inserts + verification queries
├── adf-pipelines/
│   ├── PL_Master/                     ← Master orchestration pipeline + all Data Flows
│   ├── PL_Bronze_To_Silver/           ← Bronze ingestion pipeline + Data Flows
│   └── PL_Silver_To_Gold/             ← SCD pipeline + Data Flows
├── architecture/
│   ├── architecture_diagram.drawio    ← Editable Draw.io source
│   └── architecture_diagram.png      ← Architecture diagram image
├── data/
│   ├── customers_sample.csv           ← Source customer data (80 records)
│   ├── products_sample.csv            ← Source product data (80 records)
│   └── sales_sample.json              ← Source sales data (30 records, JSON array)
├── docs/
│   ├── Retail_Sales_Pipeline_Documentation.docx ← Full technical documentation
│   └── Project_Overview.pdf           ← Project overview summary
└── screenshots/
    ├── PL_Master.png
    ├── PL_Bronze_To_Silver.png
    ├── PL_Silver_To_Gold.png
    ├── DF_Customers_Bronze_To_Silver.png
    ├── DF_Products_Bronze_To_Silver.png
    ├── DF_Sales_Bronze_To_Silver.png
    ├── DF_SCD2_Customer.png
    ├── DF_SCD1_Products.png
    └── DF_Sales_Gold.png
```

---

## 🗄️ Database Schema

### dbo.Customer (SCD Type 2)
| Column | Type | Description |
|---|---|---|
| SurrogateKey | INT IDENTITY PK | Auto-generated key — unique per version |
| CustomerID | INT | Business key — same across all versions |
| CustomerName | NVARCHAR(100) | |
| Email | NVARCHAR(100) | NULL if not provided |
| Phone | NVARCHAR(50) | NULL if not provided |
| City | NVARCHAR(50) | NULL if not provided |
| Country | NVARCHAR(50) | NULL if not provided |
| IsActive | BIT | 1 = current, 0 = historical |
| CreatedDate | DATETIME | When this version was inserted |
| CreatedBy | NVARCHAR(100) | Pipeline that created this version |
| UpdatedDate | DATETIME | NULL on insert, filled when expired |
| UpdatedBy | NVARCHAR(100) | NULL on insert, filled when expired |
| HashCol | NVARCHAR(100) | MD5 hash of non-key columns |

### dbo.Product (SCD Type 1)
| Column | Type | Description |
|---|---|---|
| ProductID | INT PK | Business key |
| ProductName | NVARCHAR(100) | |
| Category | NVARCHAR(50) | NULL if not provided |
| Price | DECIMAL(10,2) | NULL if not provided |
| StockQuantity | INT | NULL if not provided |
| HashCol | NVARCHAR(100) | MD5 hash for change detection |

### dbo.Sales (Fact Table)
| Column | Type | Description |
|---|---|---|
| SaleID | INT PK | Unique sale identifier |
| CustomerID | INT | FK to Customer (nullable) |
| ProductID | INT | FK to Product (nullable) |
| SaleDate | DATE | Transaction date |
| Quantity | INT | Units sold (nullable) |
| TotalAmount | DECIMAL(10,2) | Sale value (nullable) |

---

## 📈 Pipeline Results

| Table | Rows Loaded | Rows Rejected | Reason |
|---|---|---|---|
| Customer | 80 | 0 | — |
| Product | 80 | 0 | — |
| Sales | 25 | 5 | Null CustomerID or ProductID |

---

## 🔧 Setup & Deployment

### Prerequisites
- Azure Subscription (Free tier sufficient)
- Azure Data Factory
- Azure Data Lake Storage Gen2
- Azure SQL Database
- Azure Key Vault

### Deployment Steps
1. Create resource group `rg-retail-sales-dev`
2. Provision all Azure resources listed above
3. Add secrets to Key Vault: `sqldb-username`, `sqldb-password`, `adls-storage-key`
4. Grant ADF Managed Identity `Key Vault Secrets User` access via Access Policy
5. Run `sql-scripts/ddl_create_tables.sql` in Azure SQL Query Editor
6. Upload files from `/data` to ADLS Bronze container (`bronze/customers/`, `bronze/products/`, `bronze/sales/`)
7. Import ADF pipeline JSONs from `/adf-pipelines/` into your ADF instance
8. Trigger `PL_Master` to run the full pipeline

---

## 📚 Documentation

Full technical documentation available in [`/docs`](docs/) covering:
- Architecture decisions
- Data Flow transformation steps
- SCD Type 1 & 2 implementation details
- Validation scenarios
- Challenges & resolutions

---

## 🧠 Key Learnings

- SCD Type 2 requires a `SurrogateKey IDENTITY` column to support multiple versions of the same record without primary key conflicts
- MD5 hashing (`HashCol`) is far more efficient than column-by-column comparison for change detection
- Separating cleaning logic (Silver) from business logic (Gold) makes pipelines more resilient — Silver can be reprocessed without affecting Gold history
- JSON files with mixed schemas require source-level cleanup before Bronze ingestion
- Azure Key Vault with Managed Identity is the industry standard for credential management — zero secrets in exported pipeline JSON

---

*Shrey Parmar — Azure Data Engineering*
