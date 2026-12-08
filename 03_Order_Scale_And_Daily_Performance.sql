-- ==============================================================================
-- ANALYSIS PILAR 2: ORDER SCALE & DAILY PERFORMANCE
-- ==============================================================================
-- Question 2: What is the order scale distribution by item count and order value?
-- ==============================================================================

-- 1A. Create View for Order Scale Summary (Item Count & Value per Order)
CREATE OR REPLACE VIEW v_order_scale_summary AS
WITH order_level_summary AS(
    -- Step 1 (CTE): Aggregate line-item rows to 1 row per unique order_id
    -- Ensures item counts and transaction values are measured per complete order
    SELECT 
    order_id,
    COUNT(order_item_id) AS items_in_order,
    SUM(price) AS order_product_value,
    SUM(freight_value) AS order_freight_value,
    SUM(total_item_revenue) AS order_total_value
    FROM sa_fact_delivered_orders
    GROUP BY order_id
)
-- Step 2 (Main Query): Group orders by item count to analyze single vs. multi-item scale
SELECT
    items_in_order,
    CASE
        WHEN items_in_order = 1 THEN 'Single Item'
        ELSE 'Multi Item'
    END AS order_size_type,
    COUNT(order_id) AS total_orders,
    ROUND(AVG(order_total_value), 2) AS avg_order_value,
    ROUND(MIN(order_total_value), 2) AS min_order_value,
    ROUND(MAX(order_total_value), 2) AS max_order_value
FROM order_level_summary
GROUP BY
    items_in_order,
    order_size_type
ORDER BY items_in_order ASC;

-- 1B. Create View for Daily Order Performance (Order Volume, Items & Revenue)
CREATE OR REPLACE VIEW v_daily_order_performance AS
WITH daily_order_base AS (
    SELECT
        order_id,
        DATE(order_purchase_timestamp) AS order_date,
        COUNT(order_item_id) AS items_in_order,
        SUM(total_item_revenue) AS order_total_value
    FROM sa_fact_delivered_orders
    GROUP BY
        order_id,
        DATE(order_purchase_timestamp)
)
SELECT 
    order_date,
    COUNT(order_id) AS total_orders,
    SUM(items_in_order) AS total_items_sold,
    ROUND(SUM(order_total_value), 2) AS daily_revenue,
    ROUND(SUM(order_total_value) / COUNT(order_id), 2) AS avg_order_value
FROM daily_order_base
GROUP BY order_date
ORDER BY order_date ASC;