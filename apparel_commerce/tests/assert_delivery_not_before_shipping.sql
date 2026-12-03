-- Barang tidak mungkin sampai sebelum dikirim. Penting untuk metrik kecepatan DC (Q5).
select
    order_item_id,
    shipped_at,
    delivered_at
from {{ ref('stg_thelook__order_items') }}
where delivered_at < shipped_at
