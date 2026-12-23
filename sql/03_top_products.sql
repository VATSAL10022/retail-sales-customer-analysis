-- Q3. Which products drive revenue? Does the 80/20 (Pareto) rule hold?
WITH product AS (
    SELECT
        stock_code,
        MAX(description)            AS description,
        SUM(quantity)               AS units_sold,
        SUM(revenue)                AS revenue,
        COUNT(DISTINCT customer_id) AS customers
    FROM sales
    GROUP BY stock_code
),
ranked AS (
    SELECT
        *,
        RANK() OVER (ORDER BY revenue DESC)                          AS revenue_rank,
        100.0 * revenue / SUM(revenue) OVER ()                       AS revenue_share_pct,
        100.0 * SUM(revenue) OVER (ORDER BY revenue DESC ROWS UNBOUNDED PRECEDING)
              / SUM(revenue) OVER ()                                 AS cumulative_share_pct,
        100.0 * ROW_NUMBER() OVER (ORDER BY revenue DESC) / COUNT(*) OVER () AS product_percentile
    FROM product
)
SELECT
    revenue_rank, stock_code, description, units_sold, customers,
    ROUND(revenue, 0)              AS revenue,
    ROUND(revenue_share_pct, 2)    AS revenue_share_pct,
    ROUND(cumulative_share_pct, 1) AS cumulative_share_pct,
    ROUND(product_percentile, 1)   AS top_pct_of_products
FROM ranked
ORDER BY revenue_rank;
