-- 1 baris = 1 produk. brand & name yang null diisi 'Unknown' (lihat docs/data_profile.md)
with source as (

    select * from {{ source('thelook', 'products') }}

),

renamed as (

    select
        id                          as product_id,
        coalesce(name, 'Unknown')   as product_name,
        coalesce(brand, 'Unknown')  as brand,
        category,
        department,
        sku,
        cost,
        retail_price,
        distribution_center_id

    from source

)

select * from renamed
