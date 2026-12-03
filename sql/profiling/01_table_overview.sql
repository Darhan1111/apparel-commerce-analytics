SELECT 'orders' AS tbl, COUNT(*) AS n_rows, MIN(created_at) AS min_dt, MAX(created_at) AS max_dt,
       COUNTIF(created_at > CURRENT_TIMESTAMP()) AS future_rows
FROM `bigquery-public-data.thelook_ecommerce.orders`
UNION ALL
SELECT 'order_items', COUNT(*), MIN(created_at), MAX(created_at), COUNTIF(created_at > CURRENT_TIMESTAMP())
FROM `bigquery-public-data.thelook_ecommerce.order_items`
UNION ALL
SELECT 'users', COUNT(*), MIN(created_at), MAX(created_at), COUNTIF(created_at > CURRENT_TIMESTAMP())
FROM `bigquery-public-data.thelook_ecommerce.users`
UNION ALL
SELECT 'events', COUNT(*), MIN(created_at), MAX(created_at), COUNTIF(created_at > CURRENT_TIMESTAMP())
FROM `bigquery-public-data.thelook_ecommerce.events`
UNION ALL
SELECT 'inventory_items', COUNT(*), MIN(created_at), MAX(created_at), COUNTIF(created_at > CURRENT_TIMESTAMP())
FROM `bigquery-public-data.thelook_ecommerce.inventory_items`
UNION ALL
SELECT 'products', COUNT(*), NULL, NULL, NULL FROM `bigquery-public-data.thelook_ecommerce.products`
UNION ALL
SELECT 'distribution_centers', COUNT(*), NULL, NULL, NULL FROM `bigquery-public-data.thelook_ecommerce.distribution_centers`
ORDER BY n_rows DESC;