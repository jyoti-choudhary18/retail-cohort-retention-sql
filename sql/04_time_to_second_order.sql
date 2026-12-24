-- When do new customers place their second order?
-- Uses customers with at least 180 days of history after their first order.
WITH firsts AS (
    SELECT customer_id, order_date AS first_date,
           LEAD(order_date) OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS second_date,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date, order_id)     AS n
    FROM orders
),
gaps AS (
    SELECT julianday(second_date) - julianday(first_date) AS days
    FROM firsts
    WHERE n = 1 AND first_date <= date((SELECT MAX(order_date) FROM orders), '-180 days')
)
SELECT COUNT(*)                                                      AS new_customers,
       ROUND(100.0 * AVG(COALESCE(days <= 30, 0)), 1)                AS within_30d_pct,
       ROUND(100.0 * AVG(COALESCE(days <= 60, 0)), 1)                AS within_60d_pct,
       ROUND(100.0 * AVG(COALESCE(days <= 90, 0)), 1)                AS within_90d_pct,
       ROUND(100.0 * AVG(COALESCE(days <= 180, 0)), 1)               AS within_180d_pct
FROM gaps;
