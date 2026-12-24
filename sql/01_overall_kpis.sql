-- Size of the business and how many customers ever came back.
WITH per_customer AS (
    SELECT customer_id, COUNT(*) AS orders, SUM(revenue) AS revenue
    FROM orders GROUP BY customer_id
)
SELECT COUNT(*)                                                     AS customers,
       SUM(orders)                                                  AS orders,
       ROUND(SUM(revenue))                                          AS revenue_gbp,
       ROUND(SUM(revenue) / SUM(orders), 2)                         AS avg_order_value_gbp,
       ROUND(100.0 * AVG(orders > 1), 1)                            AS repeat_customer_pct,
       ROUND(100.0 * SUM(CASE WHEN orders > 1 THEN revenue END)
             / SUM(revenue), 1)                                     AS repeat_customer_revenue_pct
FROM per_customer;
