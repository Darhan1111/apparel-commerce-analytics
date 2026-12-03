# Data Profile — TheLook eCommerce

**Sumber:** `bigquery-public-data.thelook_ecommerce` · **Diprofiling:** 3 Des 2026 · **Query:** `sql/profiling/01–04_*.sql`

> TheLook adalah data sintetis yang di-generate ulang tiap hari, jadi angka di bawah adalah snapshot per 3 Des 2026.

---

## 1. Ringkasan tabel

| Tabel                |     Baris | Grain              | PK unik? | Rentang `created_at`    | Baris tanggal masa depan |
| -------------------- | --------: | ------------------ | -------- | ----------------------- | -----------------------: |
| events               | 2.417.750 | 1 event web        | ✅       | 2019-01-02 → 2026-12-06 |                    1.654 |
| inventory_items      |   488.298 | 1 unit stok        | –        | 2018-12-11 → 2026-12-06 |                       33 |
| order_items          |   180.905 | 1 item dalam order | ✅       | 2019-01-02 → 2026-12-06 |                    1.654 |
| orders               |   125.120 | 1 order            | ✅       | 2019-01-02 → 2026-12-03 |                        0 |
| users                |   100.000 | 1 customer         | ✅       | 2019-01-02 → 2026-12-02 |                        0 |
| products             |    29.120 | 1 produk (SKU)     | ✅       | –                       |                        – |
| distribution_centers |        10 | 1 gudang           | –        | –                       |                        – |

## 2. Keputusan: periode analisis

- **Cut-off tetap:** `created_at < '2026-12-01'` (2019-01-01 s/d 2026-11-30).
- **Alasan:** (1) ada baris bertanggal masa depan, (2) data berubah tiap hari jadi hasil perlu bisa direproduksi, (3) bulan berjalan yang belum lengkap bikin grafik tren terlihat anjlok.
- **Implementasi:** filter di model staging dbt (variabel `cutoff_date` di `dbt_project.yml`).

## 3. Kualitas data

| Cek                                                           | Hasil    | Tindakan di dbt                         |
| ------------------------------------------------------------- | -------- | --------------------------------------- |
| Duplikat primary key (5 tabel inti)                           | 0        | test `unique` + `not_null`              |
| Null kolom kunci (FK, traffic_source, session_id, event_type) | 0        | test `not_null`                         |
| `products.brand` null                                         | 24 baris | `COALESCE(brand, 'Unknown')` di staging |
| `products.name` null                                          | 2 baris  | `COALESCE(name, 'Unknown')` di staging  |
| `order_items.product_id` tanpa produk (orphan)                | 0        | test `relationships`                    |
| `sale_price` ≤ 0                                              | 0        | –                                       |
| `cost` > `sale_price`                                         | 0        | –                                       |
| `delivered_at` < `shipped_at`                                 | 0        | test custom (durasi ≥ 0)                |

### Status `order_items` vs timestamp (100% konsisten)

| Status     |   Item |    % | shipped_at | delivered_at | returned_at |
| ---------- | -----: | ---: | :--------: | :----------: | :---------: |
| Shipped    | 53.906 | 29,8 |     ✅     |      –       |      –      |
| Complete   | 45.415 | 25,1 |     ✅     |      ✅      |      –      |
| Processing | 36.062 | 19,9 |     –      |      –       |      –      |
| Cancelled  | 27.309 | 15,1 |     –      |      –       |      –      |
| Returned   | 18.213 | 10,1 |     ✅     |      ✅      |     ✅      |

→ Jadi test dbt: `accepted_values` untuk status + test custom "status vs timestamp".

## 4. Kesiapan data per pertanyaan bisnis

| #   | Pertanyaan                  | Temuan profiling                                                                                                  | Siap?                                |
| --- | --------------------------- | ----------------------------------------------------------------------------------------------------------------- | ------------------------------------ |
| 1   | Revenue & margin            | Join item→produk lengkap; GM keseluruhan **51,9%**                                                                | ✅                                   |
| 2   | Retur & cancel              | Status & `returned_at` konsisten; return 10,1%, cancel 15,1% dari item                                            | ✅                                   |
| 3   | Repeat purchase per channel | 5 channel: Search 70,0%, Organic 15,0%, Facebook 6,0%, Email 5,0%, Display 4,1%                                   | ✅ (channel kecil tetap ≥ 4 rb user) |
| 4   | Funnel                      | Event: home, department, product, cart, purchase, cancel. Sesi: product 680.905 → cart 430.291 → purchase 180.905 | ✅ dengan catatan                    |
| 5   | Kecepatan DC                | 63.628 item terkirim (Complete + Returned); durasi 0–5 hari, median 3                                             | ⚠️ variasi sempit                    |

### Catatan & risiko

- **Funnel (Q4):** jumlah event `purchase` (180.905) = jumlah baris `order_items`, artinya 1 event purchase ≈ 1 item, bukan 1 order. Funnel dihitung di level **sesi** (`int_sessions`), bukan di-join 1:1 ke orders.
- **DC (Q5):** durasi ship→deliver cuma 0–5 hari (data sintetis), jadi beda antar DC kemungkinan kecil. Rencana: tambahkan **processing time** (`created_at → shipped_at`) sebagai metrik kedua, dan laporkan apa adanya kalau ternyata seragam.
- **User belanja sebelum signup:** ditemukan lewat test dbt `relationships` (Block 7). 1 user signup setelah cut-off tapi sudah punya 1 sesi & 1 item order sebelum signup (anomali sintetis). Keputusan: cut-off hanya diterapkan ke tabel transaksi (orders, order_items, events); tabel dimensi (users, products, DC) tidak difilter supaya semua fact punya pasangan di dim.
- **Margin:** `cost` di `products` adalah biaya standar per produk; tidak ada diskon/ongkir/pajak.
- **Sandbox:** semua model dbt pakai `view`/`table` (tanpa DML/incremental), tabel expire 60 hari → pipeline harus bisa di-rebuild dengan `dbt build`.
