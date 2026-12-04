-- Tabel lebar (denormalized) untuk Looker Studio. 1 baris = 1 item order.
-- Dashboard cukup baca 1 tabel ini, tanpa blend/join di Looker Studio.
select
    f.*,

    -- produk
    p.product_name,
    p.brand,
    p.category,
    p.department,
    p.distribution_center_name,

    -- customer
    c.acquisition_channel,
    c.country                           as customer_country,
    c.age_group,
    c.gender,
    c.cohort_month,

    -- kalender
    d.year,
    d.year_month,
    d.month_start_date,
    d.week_start_date,
    d.day_name,
    d.is_weekend,
    d.n_countries_on_holiday > 0        as is_any_holiday

from {{ ref('fct_order_items') }}   as f
left join {{ ref('dim_products') }}  as p on f.product_id = p.product_id
left join {{ ref('dim_customers') }} as c on f.user_id = c.user_id
left join {{ ref('dim_date') }}      as d on f.order_date = d.date_day
