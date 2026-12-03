-- A. Q4 Funnel: jenis event & jumlah sesi
SELECT event_type, COUNT(*) AS n_events, COUNT(DISTINCT session_id) AS n_sessions
FROM `bigquery-public-data.thelook_ecommerce.events`
GROUP BY event_type ORDER BY n_events DESC;

-- B. Q3 Customer: channel akuisisi
SELECT traffic_source, COUNT(*) AS n_users
FROM `bigquery-public-data.thelook_ecommerce.users`
GROUP BY traffic_source ORDER BY n_users DESC;

-- C. Q1 Margin: orphan product & kewajaran harga
SELECT
  COUNT(*) AS n_items,
  COUNTIF(p.id IS NULL) AS orphan_product,
  COUNTIF(oi.sale_price <= 0) AS nonpositive_price,
  COUNTIF(p.cost > oi.sale_price) AS cost_gt_price,
  ROUND(100 * SAFE_DIVIDE(SUM(oi.sale_price - p.cost), SUM(oi.sale_price)), 2) AS gm_pct
FROM `bigquery-public-data.thelook_ecommerce.order_items` oi
LEFT JOIN `bigquery-public-data.thelook_ecommerce.products` p ON oi.product_id = p.id;

-- D. Q5 DC: kewajaran durasi kirim
SELECT
  COUNT(*) AS n_delivered,
  COUNTIF(delivered_at < shipped_at) AS negative_duration,
  MIN(DATE_DIFF(DATE(delivered_at), DATE(shipped_at), DAY)) AS min_days,
  APPROX_QUANTILES(DATE_DIFF(DATE(delivered_at), DATE(shipped_at), DAY), 2)[OFFSET(1)] AS median_days,
  MAX(DATE_DIFF(DATE(delivered_at), DATE(shipped_at), DAY)) AS max_days
FROM `bigquery-public-data.thelook_ecommerce.order_items`
WHERE delivered_at IS NOT NULL;