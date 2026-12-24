-- How many of the top 20% of customers have gone quiet, and what did they used to spend?
WITH spend AS (
    SELECT customer_id, SUM(revenue) AS revenue, MAX(order_date) AS last_order
    FROM orders GROUP BY customer_id
),
top AS (
    SELECT *, julianday((SELECT MAX(order_date) FROM orders)) - julianday(last_order) AS days_quiet
    FROM (SELECT *, NTILE(5) OVER (ORDER BY revenue DESC) AS quintile FROM spend)
    WHERE quintile = 1
)
SELECT CASE WHEN days_quiet <= 90  THEN '1. active (0-90 days)'
            WHEN days_quiet <= 180 THEN '2. slipping (91-180 days)'
            ELSE '3. lapsed (over 180 days)' END                    AS status,
       COUNT(*)                                                     AS customers,
       ROUND(SUM(revenue))                                          AS past_revenue_gbp,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)           AS share_of_top_customers_pct
FROM top GROUP BY status ORDER BY status;
