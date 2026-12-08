-- ==============================================================================
-- ANALYSIS PILAR 4 : ORDER STATUS AND DELIVERY PERFORMANCE
-- ==============================================================================
-- Question 4: How are orders distributed across statuses, and how timely are delivered orders?
-- ==============================================================================

-- 5A. Create View for Order Distribution Across Order Statuses
CREATE OR REPLACE VIEW v_order_status_distribution AS
WITH order_status_base AS (
    -- Step 1 (CTE): Select order_id, order_status, and customer_unique_id from orders table
    -- so each order record is kept cleanly at the order level
    SELECT
        o.order_id,
        o.order_status,
        c.customer_unique_id
    FROM olist_orders_dataset o
    INNER JOIN olist_customers_dataset c
        ON o.customer_id = c.customer_id
)
-- Step 2 (Main Query): Count orders per status and calculate percentage share
SELECT 
    order_status,
    COUNT(order_id) AS order_count,
    COUNT(DISTINCT customer_unique_id) AS unique_customers_count,
    ROUND (
        COUNT(order_id)*100.0/SUM(COUNT(order_id)) OVER (), 2
    ) AS order_percentage
FROM order_status_base
GROUP BY order_status
ORDER BY order_count DESC;

-- 5B. Create View for Delivery Timeliness Summary on Delivered Orders
CREATE OR REPLACE VIEW v_delivery_timeliness_summary AS
WITH delivery_status_base AS (
    -- Step 1 (CTE): Filter delivered orders with valid delivery and estimated dates,
    -- then classify each order as On Time or Late based on delivery date vs estimate
    SELECT 
        order_id,
        CASE
            WHEN DATE(order_delivered_customer_date) > DATE (order_estimated_delivery_date)
                THEN 'Late'
            ELSE 'On Time'
        END AS delivery_status
    FROM olist_orders_dataset
    WHERE order_status = 'delivered'
        AND order_delivered_customer_date IS NOT NULL
        AND order_estimated_delivery_date IS NOT NULL
)
-- Step 2 (Main Query): Summarize order counts and percentage share per delivery status
SELECT
    delivery_status,
    COUNT(order_id) AS order_count,
    ROUND(
        COUNT(order_id) * 100.0/SUM(COUNT(order_id)) OVER (), 
        2
    ) AS order_percentage
FROM delivery_status_base
GROUP BY delivery_status
ORDER BY order_count DESC;