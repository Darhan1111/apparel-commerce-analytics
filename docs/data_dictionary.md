# Data Dictionary — Marts (Star Schema)

**Lokasi:** BigQuery `darhan-portfolio.dbt_dev` (dev) · **Dibangun oleh:** dbt (`apparel_commerce/models/marts/`)
**Periode transaksi:** 2019-01-01 s/d 2026-11-30 (cut-off tetap, lihat `docs/data_profile.md`)

![dbt lineage](../images/dbt_lineage.png)

## Ringkasan model

| Model | Tipe | Grain | Dipakai untuk |
|---|---|---|---|
| `fct_order_items` | Fact | 1 baris = 1 item order | Q1 margin, Q2 retur/cancel, Q5 kecepatan DC |
| `fct_sessions` | Fact | 1 baris = 1 sesi web | Q4 funnel |
| `dim_customers` | Dimension | 1 baris = 1 customer | Q3 repeat purchase & cohort |
| `dim_products` | Dimension | 1 baris = 1 produk | slicing kategori/brand/DC |
| `dim_date` | Dimension | 1 baris = 1 tanggal | tren waktu, weekend, hari libur |

Relasi: `fct_order_items.product_id → dim_products`, `fct_order_items.user_id → dim_customers`, `fct_order_items.order_date → dim_date`, `fct_sessions.user_id → dim_customers` (boleh null), `fct_sessions.session_date → dim_date`. Semua dijaga test `relationships`.

---

## fct_order_items

| Kolom | Tipe | Keterangan |
|---|---|---|
| `order_item_id` | INT64 | **PK** item order |
| `order_id` | INT64 | ID order (1 order bisa banyak item) |
| `user_id` | INT64 | FK → `dim_customers` |
| `product_id` | INT64 | FK → `dim_products` |
| `distribution_center_id` | INT64 | DC asal produk |
| `order_date` | DATE | FK → `dim_date` (tanggal item dibuat) |
| `item_status` | STRING | Processing, Shipped, Complete, Cancelled, Returned |
| `is_revenue_item` | BOOL | Bukan Cancelled/Returned |
| `is_shipped_item` | BOOL | Shipped, Complete, atau Returned (penyebut return rate) |
| `is_returned` | BOOL | Status Returned |
| `is_cancelled` | BOOL | Status Cancelled |
| `created_at`, `shipped_at`, `delivered_at`, `returned_at` | TIMESTAMP | Waktu tiap tahap (null kalau belum terjadi) |
| `sale_price` | FLOAT64 | Harga jual (USD) |
| `cost` | FLOAT64 | Biaya produk (USD) |
| `gross_margin` | FLOAT64 | `sale_price - cost` (semua status) |
| `net_revenue` | FLOAT64 | `sale_price` jika `is_revenue_item`, selain itu 0 |
| `net_gross_margin` | FLOAT64 | `sale_price - cost` jika `is_revenue_item`, selain itu 0 |
| `processing_days` | FLOAT64 | Hari dari order dibuat → dikirim |
| `ship_to_deliver_days` | INT64 | Hari dari dikirim → diterima (hanya Complete & Returned) |

## fct_sessions

| Kolom | Tipe | Keterangan |
|---|---|---|
| `session_id` | STRING | **PK** sesi |
| `user_id` | INT64 | FK → `dim_customers`, null = belum login |
| `session_date` | DATE | FK → `dim_date` |
| `traffic_source` | STRING | Sumber traffic dari event pertama sesi |
| `browser` | STRING | Browser dari event pertama sesi |
| `session_start_at`, `session_end_at` | TIMESTAMP | Event pertama & terakhir |
| `session_duration_seconds` | INT64 | Durasi sesi |
| `n_events` | INT64 | Jumlah event dalam sesi |
| `reached_product` / `reached_cart` / `reached_purchase` | BOOL | Sesi sampai ke tahap ini |
| `has_cancel` | BOOL | Ada event cancel |
| `n_purchase_events` | INT64 | Jumlah event purchase (1 event = 1 item) |
| `deepest_funnel_step` | STRING | `1_browse`, `2_product`, `3_cart`, `4_purchase` |

## dim_customers

| Kolom | Tipe | Keterangan |
|---|---|---|
| `user_id` | INT64 | **PK** customer |
| `age`, `age_group` | INT64 / STRING | Umur & kelompok umur (18-24, 25-34, 35-44, 45-54, 55+) |
| `gender`, `country` | STRING | Atribut demografi (tanpa PII) |
| `acquisition_channel` | STRING | Search, Organic, Facebook, Email, Display |
| `signed_up_at` | TIMESTAMP | Waktu daftar |
| `first_order_at` | TIMESTAMP | Order valid pertama (bukan Cancelled) |
| `cohort_month` | DATE | Bulan first order |
| `second_order_at` | TIMESTAMP | Order valid kedua |
| `days_to_second_order` | INT64 | Jarak order 1 → 2 |
| `is_repeat_90d` | BOOL | Order ke-2 ≤ 90 hari setelah order pertama |
| `is_repeat_window_complete` | BOOL | First order ≥ 90 hari sebelum cut-off. **Wajib difilter saat hitung repeat rate** (hindari right-censoring) |
| `has_ordered` | BOOL | Pernah order valid |
| `lifetime_orders` | INT64 | Jumlah order valid |
| `lifetime_net_revenue`, `lifetime_net_gross_margin` | FLOAT64 | Nilai customer (USD) |

## dim_products

| Kolom | Tipe | Keterangan |
|---|---|---|
| `product_id` | INT64 | **PK** produk |
| `product_name`, `brand` | STRING | Null diisi `Unknown` |
| `category`, `department`, `sku` | STRING | Atribut produk |
| `retail_price`, `cost` | FLOAT64 | Harga katalog & biaya (USD) |
| `list_margin_pct` | FLOAT64 | `(retail_price - cost) / retail_price` |
| `distribution_center_id`, `distribution_center_name` | INT64 / STRING | DC asal |

## dim_date

| Kolom | Tipe | Keterangan |
|---|---|---|
| `date_day` | DATE | **PK** tanggal |
| `year`, `quarter`, `month`, `month_name`, `year_month` | – | Atribut kalender |
| `month_start_date`, `week_start_date` | DATE | Awal bulan / awal minggu ISO |
| `day_of_week`, `day_name`, `is_weekend` | – | 1 = Minggu |
| `n_countries_on_holiday` | INT64 | Jumlah negara (dari 6) yang libur |
| `holiday_country_codes` | STRING | Contoh: `CN, US` |
| `is_holiday_us/cn/br/kr/fr/gb` | BOOL | Flag libur per negara |
