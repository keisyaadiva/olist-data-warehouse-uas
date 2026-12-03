# Panduan Looker Studio

Dikerjakan di [Google Looker Studio](https://lookerstudio.google.com).  
**Catatan Penting:** Buat menjadi **dua laporan terpisah** (tidak digabung).

---

## Laporan 1: "Dashboard Olist E-Commerce"
* **Sumber Data:** `gold.agg_bulanan`
* **Aturan Layout:** Maksimal 4–6 visualisasi per halaman; jangan gunakan *pie chart*.

### Langkah Pembuatan:
1. **Buat Laporan & Hubungkan Data:** Klik **Create** > **Report** > pilih konektor **BigQuery** > pilih *project* > dataset `gold` > tabel `agg_bulanan`.
2. **Buat Calculated Field:**
   * Nama field: `bad_review_rate`
   * Judul tampilan: **Rasio Ulasan Buruk (%)** *(nilai akan tampil sekitar 15,78)*
   * Formula:
     ```sql
     SUM(qty_bad) / SUM(qty_reviewed) * 100
     ```
3. **Tambahkan Scorecard (3 buah):**
   * **Total Revenue:** metrik `revenue`
   * **Total Ongkir:** metrik `ongkir`
   * **Rasio Ulasan Buruk (%):** metrik `bad_review_rate`
4. **Tambahkan Time Series Chart:**
   * Dimensi: `bulan`
   * Metrik: `revenue`
5. **Tambahkan Bar Chart (Berdasarkan State):**
   * Dimensi: `state` | Metrik: `revenue`
   * Urutkan menurun (*descending*), tampilkan **10 batang**.
6. **Tambahkan Bar Chart (Berdasarkan Kategori):**
   * Dimensi: `category_name` | Metrik: `revenue`
   * Tampilkan **10 batang**, dan matikan opsi **"Show Others"**.
7. **Tambahkan Filter Kontrol:**
   * Klik **Add a control** > **Drop-down list** > atur *Control field* ke `state`.

---

## Laporan 2: "Risiko Ulasan Buruk"
* **Sumber Data:** `gold.hasil_prediksi`

### Langkah Pembuatan:
1. **Buat Laporan & Hubungkan Data:** Klik **Create** > **Report** > pilih konektor **BigQuery** > dataset `gold` > tabel `hasil_prediksi`.
2. **Buat Calculated Field:**
   * Nama field: `risiko_tinggi`
   * Formula:
     ```sql
     CASE WHEN probabilitas_risiko > 0.5 THEN 1 ELSE 0 END
     ```
3. **Tambahkan Scorecard:**
   * **Kombinasi Berisiko Tinggi:** metrik `risiko_tinggi` (atur agregasi ke **Sum**).
4. **Tambahkan Bar Chart (Berdasarkan Kategori):**
   * Dimensi: `category_name` | Metrik: `probabilitas_risiko` (ubah agregasi ke **Average**)
   * Tampilkan **10 batang**.
5. **Tambahkan Bar Chart (Berdasarkan State):**
   * Dimensi: `customer_state` | Metrik: `probabilitas_risiko` (ubah agregasi ke **Average**)
   * Tampilkan **10 batang**.
6. **Tambahkan Tabel:**
   * Dimensi: `category_name`, `customer_state`, `bulan`
   * Metrik: `probabilitas_risiko` (ubah agregasi ke **Average**)
   * Urutkan menurun (*descending*), atur *rows per page* antara **10–20**.
7. **Tambahkan Filter Kontrol:**
   * Klik **Add a control** > **Drop-down list** > atur *Control field* ke `customer_state`.

---

## Langkah Membagikan (Kedua Laporan)
1. Klik **Share** > **Manage access**.
2. Ubah akses menjadi **Anyone with the link** dengan peran **Viewer**.
3. Buka kedua tautan laporan di jendela *Incognito* browser dan pastikan semua grafik terisi data dengan normal.