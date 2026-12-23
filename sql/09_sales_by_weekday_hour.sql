-- Q9. When do customers order? (for staffing, email timing and promotions)
SELECT
    CASE CAST(STRFTIME('%w', invoice_date) AS INT)
        WHEN 0 THEN '7-Sun' WHEN 1 THEN '1-Mon' WHEN 2 THEN '2-Tue' WHEN 3 THEN '3-Wed'
        WHEN 4 THEN '4-Thu' WHEN 5 THEN '5-Fri' ELSE '6-Sat' END AS weekday,
    CAST(STRFTIME('%H', invoice_date) AS INT)  AS hour,
    COUNT(DISTINCT invoice)                    AS orders,
    ROUND(SUM(revenue), 0)                     AS revenue
FROM sales
GROUP BY weekday, hour
ORDER BY weekday, hour;
