-- 1 baris = 1 customer. Kolom PII (nama, email, alamat) sengaja tidak diambil.
-- Sengaja TIDAK difilter cut-off: dimensi harus lengkap. Ada user yang signup setelah
-- cut-off tapi sudah punya sesi/item sebelumnya (anomali data sintetis).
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

)

select * from renamed
