-- 1 baris = 1 customer. Kolom PII (nama, email, alamat) sengaja tidak diambil.
with source as (

    select * from {{ source('thelook', 'users') }}

),

renamed as (

    select
        id              as user_id,
        age,
        gender,
        city,
        state,
        country,
        traffic_source  as acquisition_channel,
        created_at      as signed_up_at

    from source
    where created_at <  timestamp('{{ var("cutoff_date") }}')

)

select * from renamed
