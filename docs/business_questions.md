# Business Questions — Apparel Commerce Analytics

**Konteks:** TheLook adalah e-commerce apparel fiktif (data `bigquery-public-data.thelook_ecommerce`). Saya berperan sebagai Analytics Engineer yang menyiapkan model data + insight untuk tim Commercial, CRM, dan Operations.

**Periode analisis:** ditentukan setelah profiling (lihat `docs/data_profile.md`).

---

## Ringkasan

| #   | Area             | Pertanyaan                                                             | Stakeholder            | Metrik utama                          |
| --- | ---------------- | ---------------------------------------------------------------------- | ---------------------- | ------------------------------------- |
| 1   | Revenue & margin | Kategori/brand mana penyumbang revenue vs gross margin sebenarnya?     | Head of Merchandising  | Revenue, Gross Margin, GM %           |
| 2   | Retur & cancel   | Produk mana yang return/cancel rate-nya abnormal, dan berapa biayanya? | Category Manager, Ops  | Return rate, Cancel rate, Lost margin |
| 3   | Customer         | Berapa repeat purchase 90 hari per channel akuisisi & cohort?          | CRM / Growth           | Repeat rate 90d, Cohort retention     |
| 4   | Funnel           | Di mana sesi paling banyak drop-off (product → cart → purchase)?       | Product / Growth       | Conversion rate per step              |
| 5   | Operasional      | Distribution center mana yang paling lambat ship-to-deliver?           | Operations / Logistics | Median & P90 delivery days            |

---

## Detail per pertanyaan

### 1. Revenue & margin per kategori/brand

- **Kenapa penting:** kategori dengan revenue besar belum tentu untung; budget promo & stok sebaiknya ke yang margin-nya sehat.
- **Definisi metrik:**
  - Revenue = `SUM(order_items.sale_price)` untuk item berstatus bukan `Cancelled`/`Returned`
  - COGS = `SUM(products.cost)` untuk item yang sama
  - Gross Margin = Revenue − COGS; GM % = Gross Margin / Revenue
- **Tabel:** `order_items`, `products`
- **Output:** ranking kategori/brand (revenue vs GM %), kuadran "revenue tinggi, margin rendah".

### 2. Return & cancel rate abnormal

- **Kenapa penting:** retur = ongkos logistik + margin hilang.
- **Definisi metrik:**
  - Return rate = item `Returned` / item terjual (Shipped + Complete + Returned)
  - Cancel rate = item `Cancelled` / total item
  - Lost margin = `SUM(sale_price − cost)` untuk item `Returned`
  - "Abnormal" = return rate > rata-rata kategori + 2 std dev (dengan minimal volume, mis. ≥ 30 item)
- **Tabel:** `order_items`, `products`
- **Output:** daftar produk/brand outlier + estimasi biaya.

### 3. Repeat purchase 90 hari per channel & cohort

- **Kenapa penting:** channel yang mendatangkan customer loyal layak dapat budget akuisisi lebih.
- **Definisi metrik:**
  - First order = order pertama customer (bukan `Cancelled`)
  - Repeat 90d = customer yang punya order ke-2 dalam ≤ 90 hari setelah first order
  - Channel = `users.traffic_source`; Cohort = bulan first order
- **Tabel:** `orders`, `users`
- **Output:** repeat rate per channel, heatmap cohort retention bulanan.

### 4. Funnel drop-off

- **Kenapa penting:** tahu step mana yang bocor → prioritas perbaikan UX/promo.
- **Definisi metrik:**
  - Sesi = `events.session_id`
  - Step: `product` → `cart` → `purchase` (dari `events.event_type`)
  - Conversion per step = sesi yang mencapai step N / sesi yang mencapai step N−1
- **Tabel:** `events`
- **Output:** funnel chart per traffic source & browser.

### 5. Kecepatan distribution center

- **Kenapa penting:** pengiriman lambat → retur & churn naik.
- **Definisi metrik:**
  - Ship-to-deliver days = `DATE_DIFF(delivered_at, shipped_at, DAY)` di level item
  - DC diambil dari `products.distribution_center_id`
  - Dilaporkan median & P90 (bukan cuma rata-rata)
- **Tabel:** `order_items`, `products`, `distribution_centers`
- **Output:** ranking DC + tren bulanan.

---

## Asumsi & batasan

- Data sintetis; tanggal bisa mencakup masa depan (dicek di profiling).
- Harga dalam USD, tanpa diskon/ongkir/pajak → "gross margin" = sale_price − cost produk.
- BigQuery sandbox: tabel expire 60 hari → pipeline harus bisa di-rebuild ulang (`dbt build`).
