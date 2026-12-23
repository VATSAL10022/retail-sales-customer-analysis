-- Q6. How big and how valuable is each RFM segment? (drives the recommendations)
WITH ref AS (
    SELECT DATE(MAX(invoice_date), '+1 day') AS ref_date FROM sales
),
base AS (
    SELECT
        customer_id,
        CAST(JULIANDAY((SELECT ref_date FROM ref)) - JULIANDAY(MAX(invoice_date)) AS INT) AS recency_days,
        COUNT(DISTINCT invoice) AS frequency,
        SUM(revenue)            AS monetary
    FROM sales
    GROUP BY customer_id
),
scored AS (
    SELECT
        *,
        NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,  -- 5 = bought most recently
        NTILE(5) OVER (ORDER BY frequency ASC)     AS f_score,  -- 5 = buys most often
        NTILE(5) OVER (ORDER BY monetary ASC)      AS m_score   -- 5 = spends the most
    FROM base
),
segmented AS (
    SELECT
        *,
        CASE
            WHEN r_score >= 4 AND f_score >= 4 THEN 'Champions'
            WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal Customers'
            WHEN r_score >= 4 AND f_score <= 2 THEN 'New / Promising'
            WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
            WHEN r_score <= 1 AND f_score <= 2 THEN 'Lost'
            ELSE 'Needs Attention'
        END AS segment
    FROM scored
)
SELECT
    segment,
    COUNT(*)                                                   AS customers,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)         AS customer_share_pct,
    ROUND(SUM(monetary), 0)                                    AS revenue,
    ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS revenue_share_pct,
    ROUND(AVG(recency_days), 0)                                AS avg_recency_days,
    ROUND(AVG(frequency), 1)                                   AS avg_orders,
    ROUND(AVG(monetary), 0)                                    AS avg_spend
FROM segmented
GROUP BY segment
ORDER BY revenue DESC;
