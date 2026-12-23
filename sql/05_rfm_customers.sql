-- Q5. RFM segmentation: score every customer on Recency, Frequency, Monetary (1-5).
-- Output is one row per customer, used in the Power BI customer page.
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
SELECT customer_id, recency_days, frequency, ROUND(monetary, 2) AS monetary,
       r_score, f_score, m_score, r_score || f_score || m_score AS rfm_code, segment
FROM segmented
ORDER BY monetary DESC;
