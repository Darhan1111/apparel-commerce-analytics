-- 1 baris = 1 sesi web. Dipakai untuk Q4 (funnel product -> cart -> purchase).
with events as (

    select * from {{ ref('stg_thelook__events') }}

),

sessions as (

    select
        session_id,
        max(user_id)                                                       as user_id,  -- null = belum login
        array_agg(traffic_source order by sequence_number limit 1)[offset(0)] as traffic_source,
        array_agg(browser order by sequence_number limit 1)[offset(0)]        as browser,
        min(event_at)                                                      as session_start_at,
        max(event_at)                                                      as session_end_at,
        count(*)                                                           as n_events,
        countif(event_type = 'product')  > 0                               as reached_product,
        countif(event_type = 'cart')     > 0                               as reached_cart,
        countif(event_type = 'purchase') > 0                               as reached_purchase,
        countif(event_type = 'cancel')   > 0                               as has_cancel,
        countif(event_type = 'purchase')                                   as n_purchase_events

    from events
    group by session_id

),

final as (

    select
        *,
        date(session_start_at)                                        as session_date,
        timestamp_diff(session_end_at, session_start_at, second)     as session_duration_seconds,
        case
            when reached_purchase then '4_purchase'
            when reached_cart     then '3_cart'
            when reached_product  then '2_product'
            else '1_browse'
        end                                                           as deepest_funnel_step

    from sessions

)

select * from final
