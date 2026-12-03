SELECT
  country,
  COUNT(*) AS n_users,
  ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct
FROM `bigquery-public-data.thelook_ecommerce.users`
GROUP BY country
ORDER BY n_users DESC;