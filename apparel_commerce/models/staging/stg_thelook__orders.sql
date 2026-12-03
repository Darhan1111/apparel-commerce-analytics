-- 1 baris = 1 order
with source as (

    select * from {{ source('thelook', 'orders') }}

),

renamed as (

    select
        order_id,
        user_id,
        status       as order_status,
        gender,
        num_of_item  as n_items,
        created_at,
        shipped_at,
        delivered_at,
        returned_at

    from source
    where created_at >= timestamp('{{ var("start_date") }}')
      and created_at <  timestamp('{{ var("cutoff_date") }}')

)

select * from renamed
