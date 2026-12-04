# Insight Memo: Apparel Commerce Analytics

**Untuk:** Head of Merchandising, CRM/Growth, Product, Operations
**Dari:** Darhan (Analytics Engineer)
**Tanggal:** 4 Desember 2026
**Periode data:** 1 Jan 2019 – 30 Nov 2026 · TheLook eCommerce (BigQuery, data sintetis)
**Dashboard:** [Looker Studio](https://lookerstudio.google.com/reporting/8861ce23-934b-45ba-b20e-8647f190e288) · **Analisis:** `notebooks/09_margin_returns.ipynb`, `notebooks/10_retention_funnel.ipynb`

---

## TL;DR

1. **Checkout adalah kebocoran terbesar.** 59% sesi yang sudah memasukkan barang ke cart tidak membeli. Menaikkan cart → purchase 5 poin ≈ **+$1,2 jt penjualan**. Ini prioritas #1.
2. **Revenue tinggi ≠ margin tinggi.** Jeans adalah kategori revenue #2 tapi GM-nya cuma 46,5% (rata-rata 51,9%). Brand denim besar semuanya di bawah rata-rata. Menaikkan GM Jeans ke rata-rata ≈ **+$50 rb margin** tanpa menambah penjualan.
3. **Retur menghapus ~13% margin ($547 rb)**, tapi masalahnya merata di semua kategori, jadi solusinya harus menyeluruh (size guide, info produk), bukan per kategori.
4. **Channel akuisisi dan kecepatan gudang bukan masalah.** Repeat rate dan konversi hampir sama di semua channel, dan semua DC sama cepatnya. Jangan alokasikan budget berdasarkan perbedaan yang tidak signifikan.

## Angka utama

| Metrik | Nilai |
|---|---:|
| Net revenue | $7,86 jt |
| Net gross margin | $4,08 jt (GM 51,9%) |
| Item terjual | 131.643 |
| Return rate (dari item terkirim) | 15,5% |
| Cancel rate (dari semua item) | 15,1% |
| Konversi sesi (purchase / sesi) | 26,0% |
| Repeat purchase ≤ 90 hari | 7,1% |

---

## Temuan per pertanyaan bisnis

### Q1. Kategori/brand mana penyumbang margin sebenarnya?
- **8 kategori "Star"** (mis. Outerwear & Coats, Sweaters, Suits & Sport Coats) = 43,8% revenue tapi **46,5% margin**. Outerwear & Coats adalah #1 (12,8% revenue, GM 55,5%).
- **6 kategori "Volume trap"** (Jeans, Swim, Fashion Hoodies, Shorts, Tops & Tees, Intimates) = 36,9% revenue tapi cuma **33,7% margin**. Jeans GM 46,5%, Tops & Tees 44,0%.
- **Brand denim mengonfirmasi pola Jeans:** Diesel (brand #1, GM 50,1%), 7 For All Mankind (48,0%), True Religion (47,5%), Joe's Jeans (47,2%).
- **Niche bermargin tinggi:** Blazers & Jackets (62,0%), Skirts (60,3%), Accessories (59,9%), Socks & Hosiery (59,7%), tapi revenue-nya kecil.

**Rekomendasi:** negosiasi ulang harga beli / kurangi diskon untuk brand denim; naikkan eksposur kategori niche lewat cross-sell dan rekomendasi produk.

### Q2. Produk mana yang return rate-nya abnormal, dan berapa biayanya?
- Retur menghapus **$546.924 gross margin** (~13% dari net margin).
- Return rate per kategori cuma 14,2%–16,4%. Uji chi-square **tidak signifikan (p = 0,94)**, jadi tidak ada kategori yang benar-benar "bermasalah".
- Outlier brand–kategori: 24 lolos z > 2, padahal ~21 memang diharapkan muncul secara kebetulan (dari 914 kombinasi). Satu yang layak dipantau: **SmartWool (Active)**, 215 item, return 24,2% (z = 3,4).

**Rekomendasi:** perbaikan menyeluruh (size guide, foto & deskripsi produk, kebijakan retur), lalu ukur dampaknya. Setiap penurunan 2 poin return rate ≈ **+$70 rb margin** yang tidak hilang.

### Q3. Channel mana yang mendatangkan customer paling loyal?
- Repeat ≤ 90 hari per channel: Display 7,5%, Email 7,3%, Search 7,2%, Organic 6,6%, Facebook 6,4%. Bedanya **tidak signifikan** (chi-square p = 0,099). Lifetime revenue per customer juga mirip ($111–$119).
- Retensi paling banyak hilang di **bulan pertama** (bulan ke-1 ±5–6% untuk cohort 2025, lalu datar 2–4%/bulan).
- Cohort 2026 terlihat lebih "lengket" (bulan ke-1 sampai 15,4%), tapi revenue bulanan juga naik tajam di 2026. Kemungkinan besar ini **efek volume data**, bukan perbaikan retensi. Perlu dinormalisasi dulu sebelum diklaim.

**Rekomendasi:** bandingkan channel dari biaya akuisisi (CAC), bukan loyalitas. Fokuskan program retensi di **30 hari pertama** setelah order pertama (email follow-up, voucher order kedua).

### Q4. Di mana sesi paling banyak drop-off?
- Funnel: lihat produk **676.439** → masuk cart **425.997 (63,0%)** → beli **175.885 (41,3%)**.
- Pola ini **sama di semua traffic source** (konversi 25,5%–26,1%, p = 0,26) dan browser. Masalahnya ada di **proses checkout**, bukan di sumber traffic.

**Rekomendasi:** email pengingat cart, checkout lebih singkat, biaya kirim ditampilkan sejak awal. Uji lewat A/B test. Estimasi: cart → purchase +5 poin (41,3% → 46,3%) ≈ **+21 rb item ≈ +$1,2 jt penjualan** (asumsi harga rata-rata ~$60/item).

### Q5. Distribution center mana yang paling lambat?
- Processing (order → dikirim): **0,54–0,57 hari** di semua 10 DC.
- Ship → deliver: **2,46–2,55 hari**. DC tercepat vs terlambat cuma beda **0,09 hari (±2 jam)**.
- Return rate per DC juga mirip (14,8%–16,4%).

**Rekomendasi:** kecepatan pengiriman bukan prioritas. Tidak perlu investasi logistik berdasarkan data ini.

---

## Prioritas aksi

| # | Aksi | Area | Estimasi dampak | Effort |
|---|---|---|---|---|
| 1 | Perbaiki checkout + email cart abandonment (A/B test) | Product/Growth | +$1,2 jt penjualan (jika +5 poin) | Sedang |
| 2 | Size guide & info produk untuk turunkan retur | Merchandising/Ops | +$70 rb margin per −2 poin return | Sedang |
| 3 | Negosiasi harga beli / diskon brand denim | Merchandising | +$50 rb margin (Jeans ke GM rata-rata) | Rendah |
| 4 | Program retensi 30 hari pertama | CRM | Naikkan repeat 7,1% (target diuji) | Rendah |
| 5 | Cross-sell kategori niche bermargin tinggi | Merchandising | Geser mix ke GM ~60% | Rendah |

## Batasan & catatan metodologi
- **Data sintetis.** TheLook di-generate otomatis, makanya banyak segmen terlihat sangat merata. Karena itu setiap perbedaan diuji statistik (chi-square, z-test) dan klaim "segmen X lebih baik" hanya dibuat kalau signifikan.
- **Margin** = `sale_price − cost` standar per produk. Tidak ada data diskon, ongkir, pajak, atau biaya akuisisi (CAC).
- **Estimasi dampak** bersifat kasar (sepanjang periode data, asumsi lain tetap) dan harus divalidasi lewat eksperimen.
- **Cut-off tetap** 30 Nov 2026 supaya hasil bisa direproduksi (data sumber berubah tiap hari). Repeat 90 hari hanya dihitung untuk customer yang window-nya sudah lengkap.

## Langkah berikutnya
1. Normalisasi retensi cohort 2026 terhadap pertumbuhan volume order.
2. Tambahkan data biaya (diskon, ongkir, CAC) kalau tersedia, supaya margin dan nilai channel lebih akurat.
3. Siapkan desain A/B test checkout (metrik utama: cart → purchase).
