-- Of customers whose first order was in month X, what share ordered again N months later?
-- December 2011 is left out because the data stops on the 9th.
WITH activity AS (
    SELECT DISTINCT customer_id,
           CAST(strftime('%Y', order_date) AS INT) * 12
             + CAST(strftime('%m', order_date) AS INT)             AS month_index,
           strftime('%Y-%m', MIN(order_date) OVER (PARTITION BY customer_id)) AS cohort
    FROM orders WHERE order_date < '2011-12-01'
),
offsets AS (
    SELECT customer_id, cohort,
           month_index - MIN(month_index) OVER (PARTITION BY customer_id) AS months_since_first
    FROM activity
),
counts AS (
    SELECT cohort, months_since_first, COUNT(*) AS active_customers
    FROM offsets GROUP BY cohort, months_since_first
)
SELECT cohort, months_since_first, active_customers,
       FIRST_VALUE(active_customers) OVER w                         AS cohort_size,
       ROUND(100.0 * active_customers / FIRST_VALUE(active_customers) OVER w, 1) AS retention_pct
FROM counts
WINDOW w AS (PARTITION BY cohort ORDER BY months_since_first)
ORDER BY cohort, months_since_first;
