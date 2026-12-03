-- A. Null di products ada di kolom mana?
SELECT
  COUNTIF(category IS NULL) AS null_category,
  COUNTIF(brand IS NULL) AS null_brand,
  COUNTIF(name IS NULL) AS null_name,
  COUNTIF(cost IS NULL) AS null_cost,
  COUNTIF(distribution_center_id IS NULL) AS null_dc
FROM `bigquery-public-data.thelook_ecommerce.products`;

-- B. Distribusi status order_items + konsistensi tanggal
SELECT
  status,
  COUNT(*) AS n_items,
  ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct,
  COUNTIF(shipped_at IS NOT NULL) AS has_shipped,
  COUNTIF(delivered_at IS NOT NULL) AS has_delivered,
  COUNTIF(returned_at IS NOT NULL) AS has_returned
FROM `bigquery-public-data.thelook_ecommerce.order_items`
GROUP BY status
ORDER BY n_items DESC;