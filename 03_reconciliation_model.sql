-- End-to-end monthly revenue and refund reconciliation between Sales and Finance views

-- 1. Sales View: Net revenue grouped by order creation month (all returns deducted from order month)
WITH sales_view AS (
  SELECT
    DATE(DATE_TRUNC(created_at, MONTH)) AS month,
    ROUND(SUM(sale_price), 2) AS sales_net_revenue
  FROM `bigquery-public-data.thelook_ecommerce.order_items`
  WHERE status NOT IN ('Cancelled', 'Returned')
  GROUP BY month
),

-- 2. Finance Gross Revenue: All non-cancelled orders recognized in the order creation month
finance_gross AS (
  SELECT
    DATE(DATE_TRUNC(created_at, MONTH)) AS month,
    ROUND(SUM(sale_price), 2) AS gross_revenue
  FROM `bigquery-public-data.thelook_ecommerce.order_items`
  WHERE status != 'Cancelled'
  GROUP BY month
),

-- 3. Finance Refunds: Deductions recognized in the actual return month
-- GREATEST() corrects synthetic records where returned_at precedes created_at
finance_refunds AS (
  SELECT
    DATE(DATE_TRUNC(GREATEST(returned_at, created_at), MONTH)) AS month,
    ROUND(SUM(sale_price), 2) AS total_refunds
  FROM `bigquery-public-data.thelook_ecommerce.order_items`
  WHERE status = 'Returned'
  GROUP BY month
)

-- 4. Final Reconciliation: Combine both views and compute the monthly timing variance
SELECT
  g.month,
  s.sales_net_revenue,
  g.gross_revenue,
  -- Replace NULL with 0 for months that had zero processed returns
  COALESCE(r.total_refunds, 0) AS finance_refunds,
  ROUND(g.gross_revenue - COALESCE(r.total_refunds, 0), 2) AS finance_net_revenue,
  ROUND(s.sales_net_revenue - (g.gross_revenue - COALESCE(r.total_refunds, 0)), 2) AS variance_amount
FROM finance_gross g
LEFT JOIN sales_view s ON g.month = s.month
LEFT JOIN finance_refunds r ON g.month = r.month
ORDER BY g.month ASC;
