-- Fakta penjualan. 1 baris = 1 item order.
-- FK: product_id -> dim_products, user_id -> dim_customers, order_date -> dim_date
select
    -- keys
    order_item_id,
    order_id,
    user_id,
    product_id,
    distribution_center_id,
    order_date,

    -- status
    item_status,
    is_revenue_item,
    is_shipped_item,
    is_returned,
    is_cancelled,

    -- waktu
    created_at,
    shipped_at,
    delivered_at,
    returned_at,

    -- measures (USD)
    sale_price,
    cost,
    gross_margin,
    net_revenue,
    net_gross_margin,

    -- measures (hari)
    processing_days,
    ship_to_deliver_days

from {{ ref('int_order_items_enriched') }}
