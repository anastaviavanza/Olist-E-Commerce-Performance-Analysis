# Olist E-Commerce Performance Analysis (Brazil)

An end-to-end e-commerce data analysis project using the Brazilian Olist public dataset. This project prepares aggregated analytical views in **MySQL** and presents business performance across sales, customer & payment behavior, and fulfillment operations in a 3-page **Power BI** report.

---

## Project Objective

To evaluate overall e-commerce performance across three operational areas:
1. **Sales Overview:** Track delivered order volume, realized revenue (`R$`), delivery rate, average order value (AOV), monthly trends, product category contribution, and basket size composition.
2. **Customer & Payment:** Compare one-time vs. repeat customer segments alongside payment method usage and average installment behavior.
3. **Operational & Delivery:** Monitor daily delivered revenue fluctuations, overall order status distribution, and delivery timeliness against estimated delivery dates.

---

## Data Source & Dataset Scope

- **Source:** [Brazilian E-Commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- **Tables Used (7 of 9 CSV files):** `olist_customers_dataset.csv`, `olist_orders_dataset.csv`, `olist_order_items_dataset.csv`, `olist_order_payments_dataset.csv`, `olist_products_dataset.csv`, `olist_sellers_dataset.csv`, and `product_category_name_translation.csv`.
- **Excluded Tables:** `olist_geolocation_dataset.csv` and `olist_order_reviews_dataset.csv` are excluded because geographic coordinate mapping and customer review sentiment analysis fall outside the current project scope.

---

## Tools & Workflow

- **MySQL:** Data exploration, multi-table joins, aggregation, data cleaning rules (`NULL` category handling), and creation of standalone analytical SQL views (`v_...`).
- **Power BI Desktop:** Data connection, basic DAX measure calculation, and 3-page report layout design.

---

## Business Rules & Data Scope

- **Core Sales Scope:** Unless stated otherwise, sales and revenue metrics focus strictly on completed orders (`order_status = 'delivered'`) in Brazilian Real (`R$` / `BRL`).
- **Missing Product Categories:** Records with `NULL` product category names are standardized as `Uncategorized`.
- **Delivered AOV Calculation:** Computed via DAX using `DIVIDE([Delivered All Revenue], [Delivered All Orders])` within matching filter contexts to prevent aggregation distortion.
- **Standalone Views Design:** Independent SQL views (such as category rankings, basket composition, customer segments, payment summaries, and overall status distributions) are intentionally kept unlinked from the monthly time slicer to avoid ambiguous cross-filtering, with clear scope notes displayed in each visual's subtitle.

---

## Dashboard Structure & Key Findings

### Page 1 — Sales Overview
- **Headline KPIs:** `96,478` Delivered Orders | `R$ 15,419,774` Delivered Revenue | `97%` Delivered Rate | `R$ 160` Delivered AOV.
- **Peak Performance:** Delivered orders and revenue peaked in **November 2017**.
- **Top Category:** **Health & Beauty** leads all categories in delivered revenue (`R$ 1.4M`), followed by Watches & Gifts (`R$ 1.3M`) and Bed Bath Table (`R$ 1.2M`).
- **Order Composition:** Single-item orders dominate delivered transactions at roughly **90.01% (~87K orders)** compared to multi-item orders (~10K).

### Page 2 — Customer & Payment
- **Customer Base:** One-time customers account for the vast majority of delivered buyers (**~91K** vs. **~3K** repeat customers).
- **Revenue Contribution:** One-time buyers drive **~R$ 15M** in delivered revenue compared to **~R$ 1M** from repeat buyers.
- **Payment Behavior:** **Credit Card** is the primary payment method by value (**~R$ 12.1M**), well ahead of Boleto (~R$ 2.8M), Voucher (~R$ 0.3M), and Debit Card (~R$ 0.2M), and is also the primary method used for multi-installment purchases.

### Page 3 — Operational & Delivery
- **Daily Revenue Trend:** Daily delivered revenue generally stays under `R$ 50K`, with a single sharp spike exceeding `R$ 150K` in late 2017.
- **Fulfillment Status:** `Delivered` orders dominate all recorded orders at **96,478**, far ahead of `Shipped` (1,107), `Canceled` (625), and `Unavailable` (609).
- **Delivery Timeliness:** **93% (~90K)** of eligible delivered orders arrived on or before the estimated delivery date, while **7% (~7K)** arrived late.

---

## Limitations & Notes

- **Historical Descriptive Scope:** Covers historical Olist records from 2016 to 2018 with descriptive performance reporting rather than predictive forecasting.
- **Static Report Export:** Shared as a static `.pdf` export alongside the `.pbix` source file due to personal Power BI Desktop account limitations without Power BI Service publishing.

---

## Repository / Folder Structure

- **Google Drive Repository:** [Olist E-Commerce Analysis](https://drive.google.com/drive/folders/1km3yi8iceCsm7yLvFu_hEXaHB22tkfP7?usp=sharing)

- **Note:** Raw CSV files and the `.pbix` source file are kept in the full Google Drive repository rather than uploaded directly to GitHub to keep the Git repository lightweight.

```text
Olist E-Commerce Analysis/
├── data/
│   └── (7 core Olist CSV files used in analysis)
├── sql/
│   ├── 01_Database_Setup_And_Cleaning.sql
│   ├── 02_Sales_Analysis.sql
│   ├── 03_Order_Scale_And_Daily_Performance.sql
│   ├── 04_Payment_And_Customer_Behavior.sql
│   └── 05_Order_Status_And_Delivery_Performance.sql
├── powerbi/
│   ├── Olist E-Commerce Performance & Operations Dashboard.pbix
│   └── Olist E-Commerce Performance & Operations Dashboard.pdf
└── presentation/
    └── Olist E-Commerce Performance & Operations Dashboard.pptx
    └── Olist E-Commerce Performance & Operations Dashboard.pdf
├── README.md