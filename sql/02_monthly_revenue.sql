-- Q2. How does revenue move month to month? Is there seasonality?
WITH monthly AS (
    SELECT
        invoice_month,
        SUM(revenue)                AS revenue,
        COUNT(DISTINCT invoice)     AS orders,
        COUNT(DISTINCT customer_id) AS active_customers
    FROM sales
    GROUP BY invoice_month
)
SELECT
    invoice_month,
    ROUND(revenue, 0)                    AS revenue,
    orders,
    active_customers,
    ROUND(revenue / orders, 2)           AS avg_order_value,
    ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY invoice_month))
          / LAG(revenue) OVER (ORDER BY invoice_month), 1) AS mom_growth_pct,
    ROUND(100.0 * (revenue - LAG(revenue, 12) OVER (ORDER BY invoice_month))
          / LAG(revenue, 12) OVER (ORDER BY invoice_month), 1) AS yoy_growth_pct
FROM monthly
ORDER BY invoice_month;
