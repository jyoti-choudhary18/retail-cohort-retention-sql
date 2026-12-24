-- How much revenue comes from the top customers? Decile 1 = highest spenders.
WITH spend AS (
    SELECT customer_id, SUM(revenue) AS revenue FROM orders GROUP BY customer_id
),
ranked AS (
    SELECT revenue, NTILE(10) OVER (ORDER BY revenue DESC) AS decile FROM spend
)
SELECT decile, COUNT(*) AS customers, ROUND(SUM(revenue)) AS revenue_gbp,
       ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 1)   AS revenue_share_pct,
       ROUND(100.0 * SUM(SUM(revenue)) OVER (ORDER BY decile)
             / SUM(SUM(revenue)) OVER (), 1)                        AS cumulative_share_pct
FROM ranked GROUP BY decile ORDER BY decile;
