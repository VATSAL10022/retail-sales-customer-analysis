-- Q1. Headline KPIs: how big is the business?
SELECT
    ROUND(SUM(revenue), 0)                                   AS total_revenue,
    COUNT(DISTINCT invoice)                                  AS total_orders,
    COUNT(DISTINCT customer_id)                              AS total_customers,
    ROUND(SUM(revenue) / COUNT(DISTINCT invoice), 2)         AS avg_order_value,
    ROUND(SUM(revenue) / COUNT(DISTINCT customer_id), 2)     AS revenue_per_customer,
    ROUND(1.0 * COUNT(DISTINCT invoice) / COUNT(DISTINCT customer_id), 2) AS orders_per_customer,
    MIN(invoice_date)                                        AS first_date,
    MAX(invoice_date)                                        AS last_date
FROM sales;
