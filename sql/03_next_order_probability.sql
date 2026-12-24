-- After a customer's Nth order, how often does another follow within 90 days?
-- Orders in the last 90 days of data are left out because their outcome is not yet known.
WITH sequenced AS (
    SELECT order_date,
           ROW_NUMBER() OVER w AS order_number,
           LEAD(order_date) OVER w AS next_date
    FROM orders
    WINDOW w AS (PARTITION BY customer_id ORDER BY order_date, order_id)
)
SELECT order_number,
       COUNT(*)                                                     AS orders,
       ROUND(100.0 * AVG(next_date IS NOT NULL
             AND julianday(next_date) - julianday(order_date) <= 90), 1) AS next_order_within_90d_pct
FROM sequenced
WHERE order_date <= date((SELECT MAX(order_date) FROM orders), '-90 days')
  AND order_number <= 10
GROUP BY order_number
ORDER BY order_number;
