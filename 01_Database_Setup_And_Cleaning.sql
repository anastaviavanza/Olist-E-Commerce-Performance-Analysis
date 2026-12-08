-- ====================================================
-- PROJECT : Olist E-Commerce Data Analysis
-- STAGE   : 01. Database Inspection & Data Cleaning
-- ====================================================

-- Step 1  : Set current activae database
USE olist_ecommerce_db;

-- Step 2  : Inspect table structure and data types for core tables
DESCRIBE olist_customers_dataset;
DESCRIBE order_dataset;
DESCRIBE order_items_dataset;
DESCRIBE order_payments_dataset;
DESCRIBE olist_products_dataset;
DESCRIBE olist_sellers_dataset;
DESCRIBE product_category_name_translation;

-- Step 3  : Data Cleaning & Quality Check

-- ====================================================
-- Table 1 : olist_customers_dataset
-- ====================================================

-- 1. Check Missing/Null Values
SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN customer_id IS NULL OR customer_id = '' THEN 1 ELSE 0 END) AS null_customer_id,
    SUM(CASE WHEN customer_unique_id IS NULL OR customer_unique_id = '' THEN 1 ELSE 0 END) AS null_customer_unique_id,
    SUM(CASE WHEN customer_zip_code_prefix IS NULL OR customer_zip_code_prefix = '' THEN 1 ELSE 0 END) AS null_customer_zip_code_prefix,
    SUM(CASE WHEN customer_city IS NULL OR customer_city = '' THEN 1 ELSE 0 END) AS null_customer_city,
    SUM(CASE WHEN customer_state IS NULL OR customer_state = '' THEN 1 ELSE 0 END) AS null_customer_state
FROM olist_customers_dataset;

/*
  FINDINGS:
  - Total records: 99,441
  - No Missing/Null Values
*/

-- 2. Column Cardinality & Uniqueness Check
SELECT 
    COUNT(*) AS total_records,
    COUNT(DISTINCT customer_id) AS unique_customer_id,
    COUNT(DISTINCT customer_unique_id) AS unique_customer_unique_id,
    COUNT(DISTINCT customer_zip_code_prefix) AS unique_zip_code,
    COUNT(DISTINCT customer_city) AS unique_city,
    COUNT(DISTINCT customer_state) AS unique_state
FROM olist_customers_dataset;

-- 3. Full Row Duplicate Check
SELECT 
    customer_id, 
    customer_unique_id, 
    customer_zip_code_prefix, 
    customer_city, 
    customer_state, 
    COUNT(*) AS duplicate_count
FROM olist_customers_dataset
GROUP BY 
    customer_id, 
    customer_unique_id, 
    customer_zip_code_prefix, 
    customer_city, 
    customer_state
HAVING COUNT(*) > 1;
/*No Duplicate Row*/

-- 4. Schema Definition & Primary Key Constraint
ALTER TABLE olist_customers_dataset
ADD PRIMARY KEY (customer_id);

-- ====================================================
-- Table 2 : olist_orders_dataset
-- ====================================================

-- 1. Check Missing/Null Values
SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN order_id IS NULL OR order_id = '' THEN 1 ELSE 0 END) AS null_order_id,
    SUM(CASE WHEN customer_id IS NULL OR customer_id = '' THEN 1 ELSE 0 END) AS null_customer_id,
    SUM(CASE WHEN order_status IS NULL OR order_status = '' THEN 1 ELSE 0 END) AS null_order_status,
    SUM(CASE WHEN order_purchase_timestamp IS NULL OR order_purchase_timestamp = '' THEN 1 ELSE 0 END) AS null_order_purchase_timestamp,
    SUM(CASE WHEN order_approved_at IS NULL OR order_approved_at = '' THEN 1 ELSE 0 END) AS null_order_approved_at,
    SUM(CASE WHEN order_delivered_carrier_date IS NULL OR order_delivered_carrier_date = '' THEN 1 ELSE 0 END) AS null_order_delivered_carrier_date,
    SUM(CASE WHEN order_delivered_customer_date IS NULL OR order_delivered_customer_date = '' THEN 1 ELSE 0 END) AS null_order_delivered_customer_date,
    SUM(CASE WHEN order_estimated_delivery_date IS NULL OR order_estimated_delivery_date = '' THEN 1 ELSE 0 END) AS null_order_estimated_delivery_date
FROM olist_orders_dataset;

/*
  FINDINGS :
  - Total records: 99,441
  - Logistics timestamps contain NULLs (approved: 160, carrier: 1,783, customer: 2,965).
*/

-- 2. Clean Up Empty Strings And Convert ThemTto Proper NULLs
UPDATE olist_orders_dataset SET order_purchase_timestamp = NULL WHERE order_purchase_timestamp = '';
UPDATE olist_orders_dataset SET order_approved_at = NULL WHERE order_approved_at = '';
UPDATE olist_orders_dataset SET order_delivered_carrier_date = NULL WHERE order_delivered_carrier_date = '';
UPDATE olist_orders_dataset SET order_delivered_customer_date = NULL WHERE order_delivered_customer_date = '';
UPDATE olist_orders_dataset SET order_estimated_delivery_date = NULL WHERE order_estimated_delivery_date = '';

-- 3. Column Cardinality & Uniqueness Check
SELECT 
    COUNT(*) AS total_records,
    COUNT(DISTINCT order_id) AS unique_order_id,
    COUNT(DISTINCT customer_id) AS unique_customer_id,
    COUNT(DISTINCT order_status) AS unique_order_status,
    COUNT(DISTINCT order_purchase_timestamp) AS unique_order_purchase_timestamp,
    COUNT(DISTINCT order_approved_at) AS unique_order_approved_at,
    COUNT(DISTINCT order_delivered_carrier_date) AS unique_order_delivered_carrier_date,
    COUNT(DISTINCT order_delivered_customer_date) AS unique_order_delivered_customer_date,
    COUNT(DISTINCT order_estimated_delivery_date) AS unique_order_estimated_delivery_date
FROM olist_orders_dataset;

-- 4. Full Row Duplicate Check
SELECT
	order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,
    COUNT(*) AS duplicate_count
FROM olist_orders_dataset
GROUP BY
	order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
HAVING COUNT(*) > 1;
/*No Duplicate Row*/

-- 5. Date Anomaly & Zero-Date Check
-- Purpose: Detect invalid 'zero-dates' ('0000-00-00 00:00:00') that might corrupt datetime casting.
SELECT 
    SUM(CASE WHEN order_purchase_timestamp = '0000-00-00 00:00:00' OR order_purchase_timestamp = '0000-00-00' THEN 1 ELSE 0 END) AS zero_purchase_time,
    SUM(CASE WHEN order_approved_at = '0000-00-00 00:00:00' OR order_approved_at = '0000-00-00' THEN 1 ELSE 0 END) AS zero_approved_time,
    SUM(CASE WHEN order_delivered_carrier_date = '0000-00-00 00:00:00' OR order_delivered_carrier_date = '0000-00-00' THEN 1 ELSE 0 END) AS zero_carrier_date,
    SUM(CASE WHEN order_delivered_customer_date = '0000-00-00 00:00:00' OR order_delivered_customer_date = '0000-00-00' THEN 1 ELSE 0 END) AS zero_customer_date,
    SUM(CASE WHEN order_estimated_delivery_date = '0000-00-00 00:00:00' OR order_estimated_delivery_date = '0000-00-00' THEN 1 ELSE 0 END) AS zero_estimated_date
FROM olist_orders_dataset;

-- 6. Type Casting Simulation / Validation Test
SELECT 
    order_id,
    order_purchase_timestamp,
    CAST(order_purchase_timestamp AS DATETIME) AS converted_purchase_time
FROM olist_orders_dataset
LIMIT 5;

-- 7. Data Transformation (Casting VARCHAR to DATETIME)
ALTER TABLE olist_orders_dataset
MODIFY COLUMN order_purchase_timestamp DATETIME,
MODIFY COLUMN order_approved_at DATETIME,
MODIFY COLUMN order_delivered_carrier_date DATETIME,
MODIFY COLUMN order_delivered_customer_date DATETIME,
MODIFY COLUMN order_estimated_delivery_date DATETIME;

-- 8. Schema Definition & Primary Key Constraint
ALTER TABLE olist_orders_dataset
ADD PRIMARY KEY (order_id);

-- ====================================================
-- Table 3 : olist_order_items_dataset
-- ====================================================

-- 1. Check Missing/Null Values
SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN order_id IS NULL OR order_id = '' THEN 1 ELSE 0 END) AS null_order_id,
    SUM(CASE WHEN order_item_id IS NULL OR order_item_id = '' THEN 1 ELSE 0 END) AS null_order_item_id,
    SUM(CASE WHEN product_id IS NULL OR product_id = '' THEN 1 ELSE 0 END) AS null_product_id,
    SUM(CASE WHEN seller_id IS NULL OR seller_id = '' THEN 1 ELSE 0 END) AS null_seller_id,
    SUM(CASE WHEN shipping_limit_date IS NULL OR shipping_limit_date = '' THEN 1 ELSE 0 END) AS null_shipping_limit_date,
    SUM(CASE WHEN price IS NULL OR price = '' THEN 1 ELSE 0 END) AS null_price,
    SUM(CASE WHEN freight_value IS NULL OR freight_value = '' THEN 1 ELSE 0 END) AS null_freight_value
FROM olist_order_items_dataset;

/*
  FINDINGS:
  - Total records: 112,650
  - No Missing/Null Values
*/

-- 2. Column Cardinality & Uniqueness Check
SELECT 
    COUNT(*) AS total_records,
    COUNT(DISTINCT order_id) AS unique_order_id,
    COUNT(DISTINCT order_item_id) AS unique_order_item_id,
    COUNT(DISTINCT product_id) AS unique_product_id,
    COUNT(DISTINCT seller_id) AS unique_seller_id,
    COUNT(DISTINCT shipping_limit_date) AS unique_shipping_limit_date,
    COUNT(DISTINCT price) AS unique_price,
    COUNT(DISTINCT freight_value) AS unique_freight_value
FROM olist_order_items_dataset;

-- 3. Full Row Duplicate Check
SELECT
	order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value,
    COUNT(*) AS duplicate_count
FROM olist_order_items_dataset
GROUP BY
	order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
HAVING COUNT(*) > 1;
/*No Duplicate Row*/

-- 4. Date Anomaly & Zero-Date Check
-- Purpose: Detect invalid 'zero-dates' ('0000-00-00 00:00:00') that might corrupt datetime casting.
SELECT 
    SUM(CASE WHEN shipping_limit_date = '0000-00-00 00:00:00' OR shipping_limit_date = '0000-00-00' THEN 1 ELSE 0 END) AS zero_shipping_limit_date
FROM olist_order_items_dataset;

-- 5: Numerical & Financial Anomaly Check
SELECT 
    -- (price column)
    SUM(CASE WHEN price = 0 OR price = 0.00 THEN 1 ELSE 0 END) AS zero_price,
    SUM(CASE WHEN price < 0 THEN 1 ELSE 0 END) AS negative_price,
    
    -- (freight_value column)
    SUM(CASE WHEN freight_value = 0 OR freight_value = 0.00 THEN 1 ELSE 0 END) AS zero_freight,
    SUM(CASE WHEN freight_value < 0 THEN 1 ELSE 0 END) AS negative_freight
FROM olist_order_items_dataset;

-- 6. Type Casting Simulation / Validation Test
SELECT 
    order_id,
    shipping_limit_date,
    CAST(shipping_limit_date AS DATETIME) AS converted_shipping_limit_date,
    price,
    CAST(price AS DECIMAL(10,2)) AS coverted_price,
    freight_value,
    CAST(freight_value AS DECIMAL(10,2)) AS coverted_freight_value
FROM olist_order_items_dataset
LIMIT 5;

-- 7. Data Transformation (Casting to DATETIME and DECIMAL)
ALTER TABLE olist_order_items_dataset
MODIFY COLUMN shipping_limit_date DATETIME,
MODIFY COLUMN price DECIMAL(10,2),
MODIFY COLUMN freight_value DECIMAL(10,2);

-- 8. Schema Definition & Composite Primary Key Constraint
ALTER TABLE olist_order_items_dataset
ADD PRIMARY KEY (order_id, order_item_id);

-- ====================================================
-- Table 4 : olist_order_payments_dataset
-- ====================================================

-- 1. Check Missing/Null Values
SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN order_id IS NULL OR order_id = '' THEN 1 ELSE 0 END) AS null_order_id,
    SUM(CASE WHEN payment_sequential IS NULL OR payment_sequential = '' THEN 1 ELSE 0 END) AS null_payment_sequential,
    SUM(CASE WHEN payment_type IS NULL OR payment_type = '' THEN 1 ELSE 0 END) AS null_payment_type,
    SUM(CASE WHEN payment_installments IS NULL OR payment_installments = '' THEN 1 ELSE 0 END) AS null_payment_installments,
    SUM(CASE WHEN payment_value IS NULL OR payment_value = '' THEN 1 ELSE 0 END) AS null_payment_value
FROM olist_order_payments_dataset;

/*
  FINDINGS :
  - Total records: 207,772
  - Payment metrics contain anomalous/missing values (installments set to NULL: 4, payment_value = 0.00: 18).
*/

-- 2. Convert Anomalous 0 Installments to NULL to Preserve Data Integrity
UPDATE olist_order_payments_dataset
SET payment_installments = NULL
WHERE payment_installments = 0;

-- 3. Column Cardinality & Uniqueness Check
SELECT 
    COUNT(*) AS total_records,
    COUNT(DISTINCT order_id) AS unique_order_id,
    COUNT(DISTINCT payment_sequential) AS unique_payment_sequential,
    COUNT(DISTINCT payment_type) AS unique_payment_type,
    COUNT(DISTINCT payment_installments) AS unique_payment_installments,
    COUNT(DISTINCT payment_value) AS unique_payment_value   
FROM olist_order_payments_dataset;

-- 4. Full Row Duplicate Check
SELECT
	order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value,
    COUNT(*) AS duplicate_count
FROM olist_order_payments_dataset
GROUP BY
	order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
HAVING COUNT(*) > 1;

-- BUSINESS CONTEXT & DECISION:
-- A. Found 103,886 completely identical duplicate rows (out of 207,772 total rows).
-- B. DECISION: We DO NOT delete raw data from the original table to maintain audit 
--    trail and data integrity. Instead, we create a clean staging table using 
--    DISTINCT to filter out the redundant duplicates.
-- C. Also handling business anomaly: 4 rows with credit card installments = 0 
--    are converted to NULL to preserve relation integrity without guessing values.

-- 5. Cleaning & Transformation : olist_order_payments_dataset
-- Create Table 5 : olist_order_payments_clean
CREATE TABLE olist_order_payments_clean AS
SELECT DISTINCT
    order_id,
    payment_sequential,
    payment_type,
    -- Handling anomalous 0 installments -> convert to NULL
    CASE 
        WHEN payment_installments = 0 THEN NULL  
        ELSE payment_installments
    END AS payment_installments,
    payment_value
FROM olist_order_payments_dataset;

-- 6. Check For Missing Or Null Values In The Clean Table
SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN order_id IS NULL OR order_id = '' THEN 1 ELSE 0 END) AS null_order_id,
    SUM(CASE WHEN payment_sequential IS NULL OR payment_sequential = '' THEN 1 ELSE 0 END) AS null_payment_sequential,
    SUM(CASE WHEN payment_type IS NULL OR payment_type = '' THEN 1 ELSE 0 END) AS null_payment_type,
    SUM(CASE WHEN payment_installments IS NULL OR payment_installments = '' THEN 1 ELSE 0 END) AS null_payment_installments,
    SUM(CASE WHEN payment_value IS NULL OR payment_value = '' THEN 1 ELSE 0 END) AS null_payment_value
FROM olist_order_payments_clean;

/*
  FINDINGS :
  - Total records: 103,886
  - Payment metrics contain anomalous/missing values (installments NULL: 2, payment_value = 0.00: 9).
*/

-- 7. Check For Duplicate Rows To Ensure Data Uniqueness
SELECT
	order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value,
    COUNT(*) AS duplicate_count
FROM olist_order_payments_clean
GROUP BY
	order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
HAVING COUNT(*) > 1; 
/*No Duplicate Row*/

-- 8. Schema Definition & Primary Key Constraint
ALTER TABLE olist_order_payments_clean
ADD PRIMARY KEY (order_id, payment_sequential);

-- ====================================================
-- Table 6 : olist_products_dataset
-- ====================================================

-- 1. Check Missing/Null Values
SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN product_id IS NULL OR product_id = '' THEN 1 ELSE 0 END) AS product_id,
    SUM(CASE WHEN product_category_name IS NULL OR product_category_name = '' THEN 1 ELSE 0 END) AS null_product_category_name,
    SUM(CASE WHEN product_name_lenght IS NULL OR product_name_lenght = '' THEN 1 ELSE 0 END) AS null_product_name_lenght,
    SUM(CASE WHEN product_description_lenght IS NULL OR product_description_lenght = '' THEN 1 ELSE 0 END) AS null_product_description_lenght,
    SUM(CASE WHEN product_photos_qty IS NULL OR product_photos_qty = '' THEN 1 ELSE 0 END) AS null_product_photos_qty,
    SUM(CASE WHEN product_weight_g IS NULL OR product_weight_g = '' THEN 1 ELSE 0 END) AS null_product_weight_g,
    SUM(CASE WHEN product_length_cm IS NULL OR product_length_cm = '' THEN 1 ELSE 0 END) AS null_product_length_cm,
    SUM(CASE WHEN product_height_cm IS NULL OR product_height_cm = '' THEN 1 ELSE 0 END) AS null_product_height_cm,
    SUM(CASE WHEN product_width_cm IS NULL OR product_width_cm = '' THEN 1 ELSE 0 END) AS null_product_width_cm
FROM olist_products_dataset;

-- BUSINESS CONTEXT & DECISION:
-- A. Identified 610 rows with synchronous missing descriptive attributes 
--    (product_category_name, name_length, description_length, photos_qty).
-- B. Identified 2 rows with synchronous missing physical dimensions 
--    (weight, length, height, width).

-- 2. Convert Missing Values To NULL To Preserve Data Integrity
UPDATE olist_products_dataset
SET 
    product_category_name = NULLIF(product_category_name, ''),
    product_name_lenght = NULLIF(product_name_lenght, ''),
    product_description_lenght = NULLIF(product_description_lenght, ''),
    product_photos_qty = NULLIF(product_photos_qty, ''),
    product_weight_g = NULLIF(product_weight_g, ''),
    product_length_cm = NULLIF(product_length_cm, ''),
    product_height_cm = NULLIF(product_height_cm, ''),
    product_width_cm = NULLIF(product_width_cm, '');

-- 3. Column Cardinality & Uniqueness Check
SELECT 
    COUNT(*) AS total_records,
    COUNT(DISTINCT product_id) AS unique_product_id,
    COUNT(DISTINCT product_category_name) AS unique_product_category_name,
    COUNT(DISTINCT product_name_lenght) AS unique_product_name_lenght,
    COUNT(DISTINCT product_description_lenght) AS unique_product_description_lenght,
    COUNT(DISTINCT product_photos_qty) AS unique_product_photos_qty,
    COUNT(DISTINCT product_weight_g) AS unique_product_weight_g,
    COUNT(DISTINCT product_length_cm) AS unique_product_length_cm,
    COUNT(DISTINCT product_height_cm) AS unique_product_height_cm,
    COUNT(DISTINCT product_width_cm) AS unique_product_width_cm
FROM olist_products_dataset;

-- 4. Check For Duplicate Rows To Ensure Data Uniqueness
SELECT
	product_id,
    product_category_name,
    product_name_lenght,
    product_description_lenght,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm,
    COUNT(*) AS duplicate_count
FROM olist_products_dataset
GROUP BY
	product_id,
    product_category_name,
    product_name_lenght,
    product_description_lenght,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
HAVING COUNT(*) > 1; 
/*No Duplicate Row*/

-- 5. Data Transformation (Casting to INTEGER)
ALTER TABLE olist_products_dataset
    MODIFY COLUMN product_name_lenght INT,
    MODIFY COLUMN product_description_lenght INT,
    MODIFY COLUMN product_photos_qty INT,
    MODIFY COLUMN product_weight_g INT,
    MODIFY COLUMN product_length_cm INT,
    MODIFY COLUMN product_height_cm INT,
    MODIFY COLUMN product_width_cm INT;

-- 6. Schema Definition & Primary Key Constraint
ALTER TABLE olist_products_dataset
ADD PRIMARY KEY (product_id);

-- ====================================================
-- Table 7 : olist_sellers_dataset
-- ====================================================

-- 1. Check Missing/Null Values
SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN seller_id IS NULL OR seller_id = '' THEN 1 ELSE 0 END) AS null_seller_id,
    SUM(CASE WHEN seller_zip_code_prefix IS NULL OR seller_zip_code_prefix = '' THEN 1 ELSE 0 END) AS null_seller_zip_code_prefix,
    SUM(CASE WHEN seller_city IS NULL OR seller_city = '' THEN 1 ELSE 0 END) AS null_seller_city,
    SUM(CASE WHEN seller_state IS NULL OR seller_state = '' THEN 1 ELSE 0 END) AS null_seller_state
FROM olist_sellers_dataset;

/*
  FINDINGS :
  - Total records: 3,095
  - No Missing/Null Values
*/

-- 2. Column Cardinality & Uniqueness Check
SELECT 
    COUNT(*) AS total_records,
    COUNT(DISTINCT seller_id) AS unique_seller_id,
    COUNT(DISTINCT seller_zip_code_prefix) AS unique_seller_zip_code_prefix,
    COUNT(DISTINCT seller_city) AS unique_seller_city,
    COUNT(DISTINCT seller_state) AS unique_seller_state
FROM olist_sellers_dataset;

-- 3. Check For Duplicate Rows To Ensure Data Uniqueness
SELECT
	seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state,
    COUNT(*) AS duplicate_count
FROM olist_sellers_dataset
GROUP BY
	seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
HAVING COUNT(*) > 1; 
/*No Duplicate Row*/

-- 4. Schema Definition & Primary Key Constraint
ALTER TABLE olist_sellers_dataset
ADD PRIMARY KEY (seller_id);

-- ====================================================
-- Table 8 : product_category_name_translation
-- ====================================================

-- 1. Check Missing/Null Values
SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN product_category_name IS NULL OR product_category_name = '' THEN 1 ELSE 0 END) AS null_product_category_name,
    SUM(CASE WHEN product_category_name_english IS NULL OR product_category_name_english = '' THEN 1 ELSE 0 END) AS null_product_category_name_english
FROM product_category_name_translation;

/*
  FINDINGS :
  - Total records: 71
  - No Missing/Null Values
*/

-- 2. Column Cardinality & Uniqueness Check
SELECT 
    COUNT(*) AS total_records,
    COUNT(DISTINCT product_category_name) AS unique_product_category_name,
    COUNT(DISTINCT product_category_name_english) AS unique_product_category_name_english
FROM product_category_name_translation;

-- 3. Check For Duplicate Rows To Ensure Data Uniqueness
SELECT
	product_category_name,
    product_category_name_english,
    COUNT(*) AS duplicate_count
FROM product_category_name_translation
GROUP BY
	product_category_name,
    product_category_name_english
HAVING COUNT(*) > 1; 
/*No Duplicate Row*/

-- 4. Schema Definition & Primary Key Constraint
ALTER TABLE product_category_name_translation
ADD PRIMARY KEY (product_category_name);

