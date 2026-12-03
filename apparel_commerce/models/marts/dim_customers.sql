-- 1 baris = 1 customer, plus atribut cohort & repeat purchase (Q3).
-- Order valid = order yang tidak Cancelled (definisi di docs/business_questions.md).
with users as (

    select * from {{ ref('stg_thelook__users') }}

),

valid_orders as (

    select
        user_id,
        order_id,
        created_at,
        row_number() over (partition by user_id order by created_at, order_id) as order_seq

    from {{ ref('stg_thelook__orders') }}
    where order_status != 'Cancelled'

),

order_stats as (

    select
        user_id,
        count(*)                                  as lifetime_orders,
        min(created_at)                           as first_order_at,
        min(if(order_seq = 2, created_at, null))  as second_order_at

    from valid_orders
    group by user_id

),

revenue as (

    select
        user_id,
        sum(net_revenue)       as lifetime_net_revenue,
        sum(net_gross_margin)  as lifetime_net_gross_margin

    from {{ ref('int_order_items_enriched') }}
    group by user_id

),

final as (

    select
        u.user_id,
        u.age,
        case
            when u.age < 25 then '18-24'
            when u.age < 35 then '25-34'
            when u.age < 45 then '35-44'
            when u.age < 55 then '45-54'
            else '55+'
        end                                                         as age_group,
        u.gender,
        u.country,
        u.acquisition_channel,
        u.signed_up_at,

        -- cohort & repeat
        os.first_order_at,
        date_trunc(date(os.first_order_at), month)                  as cohort_month,
        os.second_order_at,
        date_diff(date(os.second_order_at), date(os.first_order_at), day)  as days_to_second_order,
        coalesce(
            date_diff(date(os.second_order_at), date(os.first_order_at), day) <= 90,
            false
        )                                                           as is_repeat_90d,
        -- first order < 90 hari sebelum cutoff = jendela 90 hari belum lengkap (jangan dihitung di repeat rate)
        date(os.first_order_at) <= date_sub(date('{{ var("cutoff_date") }}'), interval 90 day)
                                                                    as is_repeat_window_complete,

        -- nilai customer
        os.first_order_at is not null                               as has_ordered,
        coalesce(os.lifetime_orders, 0)                             as lifetime_orders,
        coalesce(r.lifetime_net_revenue, 0)                         as lifetime_net_revenue,
        coalesce(r.lifetime_net_gross_margin, 0)                    as lifetime_net_gross_margin

    from users as u
    left join order_stats as os
        on u.user_id = os.user_id
    left join revenue as r
        on u.user_id = r.user_id

)

select * from final
