# Sales vs. Finance Revenue & Refund Reconciliation

**Live Interactive Dashboard:** [View Looker Studio Report]([https://google.com](https://datastudio.google.com/reporting/a9cad142-5122-4564-913d-03dc4ae2110f))

![Sales vs Finance Reconciliation Dashboard](reconciliation-dashboard.png.png)

## 1. Business Problem
In eCommerce operations, **Sales** and **Finance** dashboards frequently report conflicting monthly net revenue figures:
- **Sales View:** Recognizes revenue and deducts refunds in the original **order creation month** (`created_at`).
- **Finance View:** Recognizes gross revenue in the **order creation month** (`created_at`), but deducts refunds in the actual **return settlement month** (`returned_at`).

Because customers often return items weeks or months after purchase, monthly net revenue never matches across departments—creating confusion during month-end financial close.

## 2. Dataset & Tech Stack
- **Dataset:** Google BigQuery Public Dataset (`bigquery-public-data.thelook_ecommerce.order_items`)
- **Database & Querying:** Google BigQuery SQL (CTEs, `DATE_TRUNC`, `COALESCE`, `GREATEST`, `LEFT JOIN`)
- **BI & Visualization:** Google Looker Studio

## 3. Methodology & SQL Workflow
1. **Data Quality Audit (`01_data_quality_audit.sql`):** Audited returned line items to quantify cross-month returns and detect synthetic timestamp anomalies where `returned_at` preceded `created_at`.
2. **Sales Baseline Model (`02_sales_monthly_revenue.sql`):** Calculated monthly net revenue by excluding `Cancelled` and `Returned` items from their original purchase month.
3. **Finance & Reconciliation Model (`03_reconciliation_model.sql`):** Built modular CTEs separating gross revenue (`status != 'Cancelled'`) from month-of-return deductions (`GREATEST(returned_at, created_at)`), using `COALESCE` to handle zero-refund months and computing exact monthly variance.

## 4. Key Findings & Business Impact
- **Zero Long-Term Leakage:** Across the full multi-year history, cumulative Sales Net Revenue (**$8,150,684.09**) matches cumulative Finance Net Revenue (**$8,150,684.09**), proving a **$0.00** total variance.
- **Timing-Driven Monthly Swings:** All monthly discrepancies stem from cross-month return timing rather than missing transactions—for example, surging above **$10,000+** in peak recent months when delayed returns settle in subsequent accounting periods.
- **Executive Self-Service:** Delivered an interactive Looker Studio report allowing stakeholders to filter by date range and isolate monthly timing gaps in seconds.
