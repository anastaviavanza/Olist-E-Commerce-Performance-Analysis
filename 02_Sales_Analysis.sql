-- ==============================================================================
-- ANALYSIS PILAR 1: SALES & REVENUE TREND
-- ==============================================================================
-- Question 1: What is the total revenue and monthly sales trend for delivered orders?
-- ==============================================================================

-- 1A. Create New Tabel For Overall Total Revenue Summary
CREATE TABLE sa_fact_delivered_orders AS
SELECT
    o.order_id,
    o.customer_id,
    o.order_status,
    o.order_purchase_timestamp,
    i.order_item_id,
    i.product_id,
    i.seller_id,
    i.price,
    i.freight_value,
    (i.price + i.freight_value) AS total_item_revenue
FROM olist_orders_dataset o
INNER JOIN olist_order_items_dataset i
    ON o.order_id = i.order_id
WHERE o.order_status = 'delivered';

-- 1B. Create View Monthly Sales & Revenue Trend
CREATE OR REPLACE VIEW v_monthly_sales_trend AS
SELECT 
    DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS order_year_month,
    YEAR(order_purchase_timestamp) AS order_year,
    MONTH(order_purchase_timestamp) AS order_month_number,
    DATE_FORMAT(order_purchase_timestamp, '%M') AS order_month_name,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(order_item_id) AS total_items_sold,
    ROUND(SUM(total_item_revenue), 2) AS monthly_revenue,
    ROUND(SUM(total_item_revenue) / COUNT(DISTINCT order_id), 2) AS average_order_value
FROM sa_fact_delivered_orders
GROUP BY order_year_month, order_year, order_month_number, order_month_name;

-- 1C. Create Master Product Dimension (Portuguese & English categories)
CREATE TABLE sa_dim_products AS
SELECT
    p.product_id,
    p.product_category_name AS category_name_portuguese,
    -- Use COALESCE to fallback to Portuguese name if the English translation is missing (NULL)
    COALESCE(t.product_category_name_english, p.product_category_name) AS category_name_english,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm
FROM olist_products_dataset p
LEFT JOIN product_category_name_translation t
    ON p.product_category_name = t.product_category_name;

-- 1D. Create View Product Sales
CREATE VIEW v_top_products AS
SELECT 
    p.product_id,
    p.category_name_english,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(o.order_item_id) AS total_items_sold,
    ROUND(SUM(o.total_item_revenue), 2) AS total_revenue
FROM sa_fact_delivered_orders o
INNER JOIN sa_dim_products p 
    ON o.product_id = p.product_id
GROUP BY p.product_id, p.category_name_english;

