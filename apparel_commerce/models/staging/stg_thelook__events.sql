-- 1 baris = 1 event web. Catatan: 1 event purchase = 1 order_item, bukan 1 order.
with source as (

    select * from {{ source('thelook', 'events') }}

),

renamed as (

    select
        id               as event_id,
        session_id,
        sequence_number,
        user_id,                       -- null = pengunjung belum login
        event_type,
        uri,
        browser,
        traffic_source,
        city,
        state,
        created_at       as event_at

    from source
    where created_at >= timestamp('{{ var("start_date") }}')
      and created_at <  timestamp('{{ var("cutoff_date") }}')

)

select * from renamed
