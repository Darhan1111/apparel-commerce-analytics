-- 1 baris = 1 item order, sudah diperkaya produk, DC, dan customer.
-- Dipakai untuk Q1 (margin), Q2 (retur/cancel), Q5 (kecepatan DC).
with order_items as (

    select * from {{ ref('stg_thelook__order_items') }}

),

products as (

    select * from {{ ref('stg_thelook__products') }}

),

distribution_centers as (

    select * from {{ ref('stg_thelook__distribution_centers') }}

),

users as (

    select user_id, country, acquisition_channel
    from {{ ref('stg_thelook__users') }}

),

enriched as (

    select
        -- keys
        oi.order_item_id,
        oi.order_id,
        oi.user_id,
        oi.product_id,
        p.distribution_center_id,

        -- atribut
        p.product_name,
        p.brand,
        p.category,
        p.department,
        dc.distribution_center_name,
        u.country              as customer_country,
        u.acquisition_channel,
        oi.item_status,

        -- waktu
        oi.created_at,
        date(oi.created_at)    as order_date,
        oi.shipped_at,
        oi.delivered_at,
        oi.returned_at,

        -- flag status (definisi di docs/business_questions.md)
        oi.item_status not in ('Cancelled', 'Returned')            as is_revenue_item,
        oi.item_status in ('Shipped', 'Complete', 'Returned')      as is_shipped_item,
        oi.item_status = 'Returned'                                as is_returned,
        oi.item_status = 'Cancelled'                               as is_cancelled,

        -- uang (USD)
        oi.sale_price,
        p.retail_price,
        p.cost,
        oi.sale_price - p.cost                                     as gross_margin,
        if(oi.item_status not in ('Cancelled', 'Returned'), oi.sale_price, 0)          as net_revenue,
        if(oi.item_status not in ('Cancelled', 'Returned'), oi.sale_price - p.cost, 0) as net_gross_margin,

        -- durasi (Q5)
        round(timestamp_diff(oi.shipped_at, oi.created_at, hour) / 24, 2)  as processing_days,
        date_diff(date(oi.delivered_at), date(oi.shipped_at), day)         as ship_to_deliver_days

    from order_items as oi
    left join products as p
        on oi.product_id = p.product_id
    left join distribution_centers as dc
        on p.distribution_center_id = dc.distribution_center_id
    left join users as u
        on oi.user_id = u.user_id

)

select * from enriched
