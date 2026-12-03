-- 1 baris = 1 tanggal libur di 1 negara (hasil ingestion/load_holidays.py)
with source as (

    select * from {{ source('raw', 'public_holidays') }}

),

renamed as (

    select
        holiday_date,
        country_code,
        country_name,
        holiday_name

    from source

)

select * from renamed
