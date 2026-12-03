-- Join di int_order_items_enriched tidak boleh menggandakan/menghilangkan baris.
with counts as (

    select
        (select count(*) from {{ ref('stg_thelook__order_items') }})  as n_staging,
        (select count(*) from {{ ref('int_order_items_enriched') }}) as n_intermediate

)

select *
from counts
where n_staging != n_intermediate
