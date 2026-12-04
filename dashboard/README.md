# Dashboard: Apparel Commerce Analytics (Looker Studio)

🔗 **Link publik:** https://lookerstudio.google.com/reporting/8861ce23-934b-45ba-b20e-8647f190e288

**Sumber data:** BigQuery `darhan-portfolio.analytics` → `rpt_order_items` (1 baris = 1 item order) dan `rpt_sessions` (1 baris = 1 sesi web). Kedua tabel dibangun oleh dbt (`apparel_commerce/models/marts/reporting/`) dari star schema `fct_*` + `dim_*`.
**Periode:** 1 Jan 2019 – 30 Nov 2026 (cut-off tetap, lihat `docs/data_profile.md`).

---

## Halaman 1: Executive Overview

![Executive Overview](../images/dashboard_executive.png)

| KPI | Nilai | Definisi |
|---|---:|---|
| Net Revenue | $7,86 jt | `sale_price` item yang bukan Cancelled/Returned |
| Net Gross Margin | $4,08 jt | `sale_price − cost` untuk item yang sama |
| GM % | 51,9% | Net Gross Margin / Net Revenue |
| Items Sold | 131.643 | jumlah item revenue |
| Return Rate | 15,5% | item Returned / item terkirim (Shipped + Complete + Returned) |
| Conversion Rate | 26,0% | sesi dengan purchase / semua sesi |

Isi: tren bulanan revenue + GM %, revenue vs GM % per kategori, tabel per channel akuisisi. Filter: kategori, channel, negara, rentang tanggal.

## Halaman 2: Deep Dive

![Deep Dive](../images/dashboard_deep_dive.png)

| Section | Pesan utama |
|---|---|
| Top brand | Brand denim (Diesel, 7 For All Mankind, True Religion, Joe's Jeans) + Volcom punya GM di bawah rata-rata 51,9% |
| Return rate per kategori | Semua kategori 14–16%, dekat rata-rata 15,5% (chi-square p = 0,94 → tidak signifikan) |
| Funnel | Product → Cart 63,0%, Cart → Purchase 41,3%; merata di semua traffic source (25,5–26,1%) → kebocoran ada di checkout |
| Distribution center | Processing 0,54–0,57 hari, ship → deliver 2,46–2,55 hari → kecepatan bukan masalah |

## Calculated field (Looker Studio)

| Field | Sumber | Formula |
|---|---|---|
| GM % | rpt_order_items | `SUM(net_gross_margin) / SUM(net_revenue)` |
| Return Rate | rpt_order_items | `SUM(CASE WHEN is_returned THEN 1 ELSE 0 END) / SUM(CASE WHEN is_shipped_item THEN 1 ELSE 0 END)` |
| Items Sold | rpt_order_items | `SUM(CASE WHEN is_revenue_item THEN 1 ELSE 0 END)` |
| Avg Processing Days | rpt_order_items | `ROUND(AVG(processing_days), 2)` |
| Avg Ship to Deliver Days | rpt_order_items | `ROUND(AVG(ship_to_deliver_days), 2)` |
| Conversion Rate | rpt_sessions | `SUM(CASE WHEN reached_purchase THEN 1 ELSE 0 END) / COUNT(session_id)` |
| Product to Cart | rpt_sessions | `SUM(CASE WHEN reached_cart THEN 1 ELSE 0 END) / SUM(CASE WHEN reached_product THEN 1 ELSE 0 END)` |
| Cart to Purchase | rpt_sessions | `SUM(CASE WHEN reached_purchase THEN 1 ELSE 0 END) / SUM(CASE WHEN reached_cart THEN 1 ELSE 0 END)` |

## Catatan
- Data TheLook adalah **data sintetis**. Perbedaan antar segmen diuji statistik di `notebooks/09_margin_returns.ipynb` dan `notebooks/10_retention_funnel.ipynb`.
- Project memakai **BigQuery sandbox**: tabel otomatis expire 60 hari. Kalau dashboard kosong, jalankan ulang `dbt build --target prod` dari folder `apparel_commerce/`.
