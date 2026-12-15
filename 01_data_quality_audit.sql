-- Audit returned items to detect timestamp anomalies and verify cross-month return timing
SELECT
  COUNT(*) AS total_returned_items,
  -- Flag records where return timestamp precedes order creation (synthetic data anomaly)
  COUNTIF(returned_at < created_at) AS invalid_return_dates,
  -- Quantify returns processed in a later month than the original purchase
  COUNTIF(DATE_TRUNC(returned_at, MONTH) > DATE_TRUNC(created_at, MONTH)) AS cross_month_returns
FROM `bigquery-public-data.thelook_ecommerce.order_items`
WHERE status = 'Returned';
