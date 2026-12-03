-- 1 baris = 1 tanggal (start_date s/d sehari sebelum cutoff_date), plus flag hari libur.
with dates as (

    select date_day
    from unnest(
        generate_date_array(
            date('{{ var("start_date") }}'),
            date_sub(date('{{ var("cutoff_date") }}'), interval 1 day)
        )
    ) as date_day

),

holiday_flags as (

    select
        holiday_date,
        count(*)                                                as n_countries_on_holiday,
        string_agg(country_code, ', ' order by country_code)   as holiday_country_codes,
        logical_or(country_code = 'US')                         as is_holiday_us,
        logical_or(country_code = 'CN')                         as is_holiday_cn,
        logical_or(country_code = 'BR')                         as is_holiday_br,
        logical_or(country_code = 'KR')                         as is_holiday_kr,
        logical_or(country_code = 'FR')                         as is_holiday_fr,
        logical_or(country_code = 'GB')                         as is_holiday_gb

    from {{ ref('stg_raw__public_holidays') }}
    group by holiday_date

),

final as (

    select
        d.date_day,
        extract(year from d.date_day)                   as year,
        extract(quarter from d.date_day)                as quarter,
        extract(month from d.date_day)                  as month,
        format_date('%b', d.date_day)                   as month_name,
        format_date('%Y-%m', d.date_day)                as year_month,
        date_trunc(d.date_day, month)                   as month_start_date,
        date_trunc(d.date_day, isoweek)                 as week_start_date,
        extract(dayofweek from d.date_day)              as day_of_week,   -- 1 = Minggu
        format_date('%A', d.date_day)                   as day_name,
        extract(dayofweek from d.date_day) in (1, 7)    as is_weekend,

        coalesce(h.n_countries_on_holiday, 0)           as n_countries_on_holiday,
        h.holiday_country_codes,
        coalesce(h.is_holiday_us, false)                as is_holiday_us,
        coalesce(h.is_holiday_cn, false)                as is_holiday_cn,
        coalesce(h.is_holiday_br, false)                as is_holiday_br,
        coalesce(h.is_holiday_kr, false)                as is_holiday_kr,
        coalesce(h.is_holiday_fr, false)                as is_holiday_fr,
        coalesce(h.is_holiday_gb, false)                as is_holiday_gb

    from dates as d
    left join holiday_flags as h
        on d.date_day = h.holiday_date

)

select * from final
