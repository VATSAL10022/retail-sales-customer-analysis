-- Q8. How much revenue comes from repeat customers vs one-time buyers?
WITH per_customer AS (
    SELECT customer_id, COUNT(DISTINCT invoice) AS orders, SUM(revenue) AS revenue
    FROM sales
    GROUP BY customer_id
)
SELECT
    CASE WHEN orders = 1 THEN 'One-time buyer' ELSE 'Repeat customer' END AS customer_type,
    COUNT(*)                                                      AS customers,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)            AS customer_share_pct,
    ROUND(SUM(revenue), 0)                                        AS revenue,
    ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 1)    AS revenue_share_pct
FROM per_customer
GROUP BY customer_type;
