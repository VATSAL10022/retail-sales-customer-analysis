-- Q7. Cohort retention: of customers who first bought in month X,
--     what % came back 1, 2, 3 ... months later?
WITH customer_months AS (
    SELECT DISTINCT
        customer_id,
        CAST(SUBSTR(invoice_month, 1, 4) AS INT) * 12 + CAST(SUBSTR(invoice_month, 6, 2) AS INT) AS month_num,
        invoice_month
    FROM sales
),
first_purchase AS (
    SELECT customer_id, MIN(month_num) AS cohort_num, MIN(invoice_month) AS cohort_month
    FROM customer_months
    GROUP BY customer_id
),
activity AS (
    SELECT f.cohort_month, cm.month_num - f.cohort_num AS months_since_first, cm.customer_id
    FROM customer_months cm
    JOIN first_purchase f USING (customer_id)
)
SELECT
    cohort_month,
    months_since_first,
    COUNT(DISTINCT customer_id) AS active_customers,
    ROUND(100.0 * COUNT(DISTINCT customer_id)
          / FIRST_VALUE(COUNT(DISTINCT customer_id)) OVER (
                PARTITION BY cohort_month ORDER BY months_since_first), 1) AS retention_pct
FROM activity
GROUP BY cohort_month, months_since_first
ORDER BY cohort_month, months_since_first;
