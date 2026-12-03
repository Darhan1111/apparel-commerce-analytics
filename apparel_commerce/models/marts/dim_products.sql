-- 1 baris = 1 produk, lengkap dengan DC asal.
with products as (

    select * from {{ ref('stg_thelook__products') }}

),

distribution_centers as (

    select * from {{ ref('stg_thelook__distribution_centers') }}

),

final as (

    select
        p.product_id,
        p.product_name,
        p.brand,
        p.category,
        p.department,
        p.sku,
        p.retail_price,
        p.cost,
        round(safe_divide(p.retail_price - p.cost, p.retail_price), 4)  as list_margin_pct,
        p.distribution_center_id,
        dc.distribution_center_name

    from products as p
    left join distribution_centers as dc
        on p.distribution_center_id = dc.distribution_center_id

)

select * from final
