-- ==============================================================================
-- ANALYSIS PILAR 3 : PAYMENT & CUSTOMER BEHAVIOR
-- ==============================================================================
-- Question 3: How are payment methods distributed (transaction/payment count, orders, total/avg payment value, and avg installments) across delivered orders?
-- ==============================================================================

-- 1A. Create View for Payment Method Summary on Delivered Orders
CREATE OR REPLACE VIEW v_payment_method_summary AS
WITH delivered_orders_ids AS (
    -- Step 1 (CTE): Get distinct delivered order_ids to filter payments cleanly
    -- without multiplying rows by the number of items in an order
    SELECT DISTINCT
        order_id
    FROM sa_fact_delivered_orders
)
-- Step 2 (Main Query): Inner join with cleaned payments and summarize by payment_type
SELECT
    p.payment_type,
    COUNT(*) AS payment_rows_count,
    COUNT(DISTINCT p.order_id) AS orders_count,
    ROUND(SUM(p.payment_value), 2) AS total_payment_value,
    ROUND(AVG(p.payment_value), 2) AS avg_payment_value,
    ROUND(AVG(p.payment_installments),2) AS avg_installments
FROM delivered_orders_ids d
INNER JOIN olist_order_payments_clean p
    ON d.order_id = p.order_id
GROUP BY p.payment_type
ORDER BY total_payment_value DESC;

-- 1B. Create View for Customer Order Behavior on Delivered Orders
CREATE OR REPLACE VIEW v_customer_order_behavior AS
WITH order_level_delivered AS (
    -- Step 1 (CTE): Aggregate by order_id and customer_unique_id first
    -- so each delivered order's revenue is calculated once without item fan-out
    SELECT
        o.order_id,
        c.customer_unique_id,
        COALESCE(SUM(oi.price + oi.freight_value), 0) AS order_revenue
    FROM olist_orders_dataset o
    INNER JOIN olist_customers_dataset c
        ON o.customer_id = c.customer_id
    LEFT JOIN olist_order_items_dataset oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY 
        o.order_id,
        c.customer_unique_id
),
customer_level_summary AS (
    -- Step 2 (CTE): Roll up per customer_unique_id to measure repeat orders
    -- and total spending per unique customer
    SELECT 
        customer_unique_id,
        COUNT(order_id) AS delivered_orders_count,
        SUM(order_revenue) AS total_customer_spend,
        CASE
            WHEN COUNT(order_id) >= 2 THEN 'Repeat Customer'
            ELSE 'One-Time Customer'
        END AS customer_type
        FROM order_level_delivered
        GROUP BY customer_unique_id
)
-- Step 3 (Main Query): Compare customer counts, order frequency, and revenue
SELECT
    customer_type,
    COUNT(customer_unique_id) AS customers_count,
    ROUND(AVG(delivered_orders_count), 2) AS avg_delivered_orders,
    ROUND(SUM(total_customer_spend), 2) AS total_revenue,
    ROUND(AVG(total_customer_spend), 2) AS avg_spend_per_customer
FROM customer_level_summary
GROUP BY customer_type
ORDER BY customers_count DESC;
