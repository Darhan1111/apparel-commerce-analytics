-- Fakta sesi web (funnel). 1 baris = 1 sesi.
-- FK: user_id -> dim_customers (null = belum login), session_date -> dim_date
select
    session_id,
    user_id,
    session_date,
    traffic_source,
    browser,
    session_start_at,
    session_end_at,
    session_duration_seconds,
    n_events,
    reached_product,
    reached_cart,
    reached_purchase,
    has_cancel,
    n_purchase_events,
    deepest_funnel_step

from {{ ref('int_sessions') }}
