-- Semua model staging bertanggal harus berhenti sebelum cutoff_date.
{% set cutoff = "timestamp('" ~ var('cutoff_date') ~ "')" %}

select 'stg_thelook__order_items' as model_name, count(*) as n_rows
from {{ ref('stg_thelook__order_items') }}
where created_at >= {{ cutoff }}
having count(*) > 0

union all

select 'stg_thelook__orders', count(*)
from {{ ref('stg_thelook__orders') }}
where created_at >= {{ cutoff }}
having count(*) > 0

union all

select 'stg_thelook__events', count(*)
from {{ ref('stg_thelook__events') }}
where event_at >= {{ cutoff }}
having count(*) > 0

union all

select 'stg_thelook__users', count(*)
from {{ ref('stg_thelook__users') }}
where signed_up_at >= {{ cutoff }}
having count(*) > 0
