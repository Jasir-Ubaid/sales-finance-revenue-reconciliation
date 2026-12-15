-- Calculate monthly net revenue from the Sales team's perspective
-- Business Rule: Exclude cancelled orders and deduct all returns in the original order month
SELECT
  DATE(DATE_TRUNC(created_at, MONTH)) AS revenue_month,
  ROUND(SUM(sale_price), 2) AS sales_net_revenue
FROM `bigquery-public-data.thelook_ecommerce.order_items`
WHERE status NOT IN ('Cancelled', 'Returned')
GROUP BY revenue_month
ORDER BY revenue_month ASC;
