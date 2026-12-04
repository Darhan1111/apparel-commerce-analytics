-- Tabel lebar untuk Looker Studio. 1 baris = 1 sesi web (funnel).
select
    s.*,
    d.year,
    d.year_month,
    d.month_start_date,
    d.week_start_date,
    d.is_weekend

from {{ ref('fct_sessions') }} as s
left join {{ ref('dim_date') }} as d on s.session_date = d.date_day
