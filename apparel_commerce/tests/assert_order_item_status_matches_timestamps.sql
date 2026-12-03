-- Status item harus konsisten dengan timestamp-nya (temuan profiling Block 2).
-- Test lolos kalau query ini mengembalikan 0 baris.
select
    order_item_id,
    item_status,
    shipped_at,
    delivered_at,
    returned_at
from {{ ref('stg_thelook__order_items') }}
where
    (item_status in ('Processing', 'Cancelled')
        and (shipped_at is not null or delivered_at is not null or returned_at is not null))
    or (item_status = 'Shipped'
        and (shipped_at is null or delivered_at is not null or returned_at is not null))
    or (item_status = 'Complete'
        and (shipped_at is null or delivered_at is null or returned_at is not null))
    or (item_status = 'Returned'
        and (shipped_at is null or delivered_at is null or returned_at is null))
