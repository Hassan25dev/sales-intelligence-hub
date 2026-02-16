# 📘 Data Dictionary – Sales Intelligence Hub

This document describes the structure, fields, and meaning of the datasets used in the **Sales Intelligence Hub – Power BI Dashboard** project.

---

## 🧾 Overview

The data model follows a **Star Schema** design composed of:

- **Fact Table:** Sales
- **Dimension Tables:** Date, Product, Vendor, Client, Category

This structure ensures performance, scalability, and accurate analytical calculations.

---

## 📊 Fact Table: `Fact_Sales`

Contains transactional sales data. Each row represents a single sales transaction.

| Column Name | Data Type | Description | Example |
|------------|---------|------------|--------|
| `Sale_ID` | Integer | Unique identifier for each transaction | 102345 |
| `Date_ID` | Date / Key | Foreign key linked to Date table | 2025-01-15 |
| `Product_ID` | Integer | Foreign key linked to Product table | 501 |
| `Vendor_ID` | Integer | Foreign key linked to Vendor table | 12 |
| `Client_ID` | Integer | Foreign key linked to Client table | 305 |
| `Quantity` | Integer | Number of units sold | 3 |
| `Unit_Price` | Decimal | Price per unit | 250.00 |
| `Total_Revenue` | Decimal | Quantity × Unit Price | 750.00 |
| `Cost` | Decimal | Cost of goods sold | 450.00 |
| `Margin` | Decimal | Revenue − Cost | 300.00 |

---

## 📅 Dimension Table: `Dim_Date`

Used for time intelligence calculations (YTD, QTD, MTD, YoY).

| Column Name | Data Type | Description | Example |
|------------|---------|------------|--------|
| `Date_ID` | Date | Unique date value | 2025-01-15 |
| `Year` | Integer | Year number | 2025 |
| `Quarter` | Text | Quarter label | Q1 |
| `Month` | Text | Month name | January |
| `Month_Number` | Integer | Month order | 1 |
| `Day` | Integer | Day of month | 15 |

---

## 📦 Dimension Table: `Dim_Product`

Contains product hierarchy and classification.

| Column Name | Data Type | Description | Example |
|------------|---------|------------|--------|
| `Product_ID` | Integer | Unique product identifier | 501 |
| `Product_Name` | Text | Product label | MacBook Pro |
| `Category` | Text | High-level category | Informatique |
| `Subcategory` | Text | Detailed classification | Laptops |
| `Brand` | Text | Product brand | Apple |

---

## 👤 Dimension Table: `Dim_Vendor`

Represents sales representatives or vendors.

| Column Name | Data Type | Description | Example |
|------------|---------|------------|--------|
| `Vendor_ID` | Integer | Unique vendor ID | 12 |
| `Vendor_Name` | Text | Full name | ALAOUI Houda |
| `Region` | Text | Sales region | Casablanca |
| `Department` | Text | Business unit | Retail |

---

## 🧑‍💼 Dimension Table: `Dim_Client`

Contains client/customer information.

| Column Name | Data Type | Description | Example |
|------------|---------|------------|--------|
| `Client_ID` | Integer | Unique client identifier | 305 |
| `Client_Name` | Text | Client name | TechStore SARL |
| `Client_Type` | Text | Segment type | B2B |
| `City` | Text | Client city | Rabat |

---

## 🧮 Calculated Measures (DAX Examples)

| Measure Name | Description |
|-------------|------------|
| `Total Revenue (CA)` | Sum of all sales revenue |
| `Total Cost` | Sum of all costs |
| `Margin %` | Margin ÷ Revenue |
| `CA YTD` | Revenue Year-to-Date |
| `CA QTD` | Revenue Quarter-to-Date |
| `CA MTD` | Revenue Month-to-Date |
| `CA N-1` | Revenue same period last year |
| `Growth %` | (CA − CA N-1) ÷ CA N-1 |

---

## 🔗 Relationships

| From Table | Column | To Table | Column | Type |
|-----------|-------|---------|--------|------|
| Fact_Sales | Date_ID | Dim_Date | Date_ID | Many-to-One |
| Fact_Sales | Product_ID | Dim_Product | Product_ID | Many-to-One |
| Fact_Sales | Vendor_ID | Dim_Vendor | Vendor_ID | Many-to-One |
| Fact_Sales | Client_ID | Dim_Client | Client_ID | Many-to-One |

---

## 📌 Notes

- All financial values are stored in **Decimal** format.
- Date table is mandatory for **Time Intelligence**.
- Star schema ensures optimal Power BI performance.
- Measures are centralized in a **DAX Measures Table** for maintainability.

---

**End of Document**
