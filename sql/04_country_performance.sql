-- Q4. Which markets matter, and how dependent is the business on the home market?
SELECT
    country,
    ROUND(SUM(revenue), 0)                                    AS revenue,
    COUNT(DISTINCT customer_id)                               AS customers,
    COUNT(DISTINCT invoice)                                   AS orders,
    ROUND(SUM(revenue) / COUNT(DISTINCT invoice), 2)          AS avg_order_value,
    ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 2) AS revenue_share_pct,
    RANK() OVER (ORDER BY SUM(revenue) DESC)                  AS revenue_rank
FROM sales
GROUP BY country
ORDER BY revenue DESC;
