# Olist E-Commerce Performance & Operations

An end-to-end analysis of 96,478 delivered Olist orders in Brazil, 2016 to 2018. The project cleans and models the data in **MySQL** and reports sales, customer and payment behavior, and delivery performance in a 3-page **Power BI** dashboard.

**Headline results:** R$ 15,419,774 delivered revenue, R$ 160 average order value, 94.4% of revenue from one-time buyers, and 93% of delivered orders arriving on time.

---

## Project Objective

To describe the sales, customer, and delivery performance of delivered orders across three areas:

1. **Sales Overview:** Delivered orders, revenue in R$, delivery rate, average order value (AOV), monthly trend, top categories, and basket size.
2. **Customer & Payment:** One-time and repeat customers, payment methods, and installments.
3. **Operational & Delivery:** Daily revenue, order status mix, and delivery timeliness against estimated delivery dates.

---

## Dashboard Preview

![Sales Overview](images/sales_overview.png)
![Customer & Payment](images/customer_payment.png)
![Operational & Delivery](images/operational_delivery.png)

---

## Data Source & Dataset Scope

- **Source:** [Brazilian E-Commerce Public Dataset by Olist, Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- **Tables used, 7 of 9 CSV files:** `olist_customers_dataset.csv`, `olist_orders_dataset.csv`, `olist_order_items_dataset.csv`, `olist_order_payments_dataset.csv`, `olist_products_dataset.csv`, `olist_sellers_dataset.csv`, and `product_category_name_translation.csv`.
- **Excluded tables:** `olist_geolocation_dataset.csv` and `olist_order_reviews_dataset.csv`, because geographic mapping and review analysis are outside the project scope.
- **Period:** Delivered orders from September 2016 to August 2018.

---

## Tools & Workflow

1. **Clean (MySQL):** Handled nulls and empty values, set data types and keys, and removed duplicate payments through a staging table.
2. **Model (MySQL):** Built `sa_fact_delivered_orders`, `sa_dim_products`, and analytical views prefixed `v_`.
3. **Visualize (Power BI Desktop):** Connected the views, wrote basic DAX measures, and built a 3-page report.

---

## Business Rules

- **Sales scope:** Sales and customer metrics cover delivered orders only, where `order_status = 'delivered'`, in Brazilian Real.
- **Revenue:** Product price plus freight for delivered orders.
- **Categories:** Category names come from the English translation table. Products with an empty category are labeled `Uncategorized`.
- **AOV:** Delivered revenue divided by delivered orders, calculated with `DIVIDE([Delivered All Revenue], [Delivered All Orders])` in matching filter contexts.
- **On-time delivery:** A delivered order is on time when it arrives on or before the estimated delivery date. Only orders with valid delivery and estimated dates are counted.
- **Customers:** Counted by unique customer ID. A repeat customer has more than one delivered order.
- **Standalone views:** Overall views, such as category ranking, basket size, customer segments, payment summary, and order status, are not linked to the Year and Month slicers, so their totals stay fixed. Each visual subtitle states its scope.

---

## Key Findings

### Page 1: Sales Overview
- **Headline KPIs:** 96,478 delivered orders, R$ 15,419,774 delivered revenue, 97% delivered rate, and R$ 160 AOV.
- **Peak month:** Orders and revenue peaked in November 2017.
- **Top categories:** Health & Beauty leads with R$ 1.4M, followed by Watches & Gifts with R$ 1.3M and Bed, Bath & Table with R$ 1.2M.
- **Basket size:** About 90% of delivered orders contain a single item.

### Page 2: Customer & Payment
- **Customers:** About 91K customers bought once and about 3K bought again.
- **Revenue:** One-time buyers bring R$ 14.56M, or 94.4% of delivered revenue. Repeat buyers bring R$ 0.86M, or 5.6%.
- **Payment methods:** Credit Card leads with R$ 12.1M in payments and 74,304 orders. Boleto follows with R$ 2.8M and 19,191 orders. Voucher and Debit Card are small, at R$ 0.3M with 3,679 orders and R$ 0.2M with 1,485 orders.
- **Installments:** Credit Card payments average 4 installments. All other methods average 1.

### Page 3: Operational & Delivery
- **Daily revenue:** Revenue grew through 2017 and stayed at a higher level in 2018.
- **Spike on 24 November 2017:** Revenue reached R$ 175,178 from 1,147 orders. AOV that day was R$ 152.73, below the overall R$ 160, so the spike came from order volume, not larger baskets.
- **Order status:** Delivered orders make up 97% of all recorded orders at 96,478. Shipped, Canceled, and Unavailable orders number 1,107, 625, and 609.
- **Delivery timeliness:** 89,936 delivered orders arrived on time, or 93%. 6,534 arrived late, or 7%.

---

## Recommendations

- Encourage a second purchase among the 91K one-time buyers, about 97% of customers.
- Test bundle offers in top categories such as Health & Beauty to raise the multi-item share, now about 10%.
- Investigate the 6,534 late deliveries and the 625 canceled and 609 unavailable orders.
- Prepare stock and fulfillment for sudden order surges like 24 November 2017.

---

## Limitations & Notes

- **Descriptive scope:** Covers historical records from 2016 to 2018 with descriptive reporting, without forecasting or causal analysis.
- **Period:** Delivered orders appear from September 2016 to August 2018. No delivered orders appear for November 2016.
- **Timeliness:** Measured for delivered orders only.
- **Not analyzed:** Review scores, seller performance, and geography.
- **Spike cause:** The dataset has no promotion or holiday labels, so the cause of the 24 November 2017 spike is not assessed.
- **Payment counts:** Order counts by payment method overlap, because one order can use more than one method.
- **Static export:** Shared as a PDF alongside the `.pbix` source file, because Power BI Service publishing is unavailable on a personal account.

---

## Repository / Folder Structure

- **Google Drive repository:** [Olist E-Commerce Analysis](https://drive.google.com/drive/folders/1km3yi8iceCsm7yLvFu_hEXaHB22tkfP7?usp=sharing)
- **Note:** Raw CSV files and the `.pbix` source file are kept in the Google Drive repository to keep this Git repository lightweight.

```text
Olist E-Commerce Analysis/
├── data/
│   └── 7 core Olist CSV files used in the analysis
├── sql/
│   ├── 01_Database_Setup_And_Cleaning.sql
│   ├── 02_Sales_Analysis.sql
│   ├── 03_Order_Scale_And_Daily_Performance.sql
│   ├── 04_Payment_And_Customer_Behavior.sql
│   └── 05_Order_Status_And_Delivery_Performance.sql
├── powerbi/
│   ├── Olist E-Commerce Performance & Operations Dashboard.pbix
│   └── Olist E-Commerce Performance & Operations Dashboard.pdf
├── presentation/
│   ├── Olist E-Commerce Performance & Operations Dashboard.pptx
│   └── Olist E-Commerce Performance & Operations Dashboard.pdf
└── README.md
```

---

## Author

**Anastavia Vanza Azzahra**, Junior Data Analyst |
[LinkedIn](https://www.linkedin.com/in/anastavia-vanza-azzahra-514837410/) 