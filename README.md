# Data Warehouse E-Commerce Olist: Prediksi Risiko Ulasan Buruk

Proyek UAS Data Warehouse (Universitas Jenderal Soedirman, Pertemuan 9-15).
Cloud Data Warehouse *end-to-end* di Google BigQuery dengan arsitektur Medallion
(*Bronze*, *Silver*, *Gold*), ETL inkremental, optimasi, keamanan data, query OLAP,
model BigQuery ML, dan dashboard Looker Studio.

## Pertanyaan bisnis

Kombinasi kategori produk dan negara bagian (*state*) pelanggan mana yang berisiko
menerima ulasan buruk (skor 1-2) pada bulan tertentu, dan keputusan apa yang bisa
diambil dari prediksi itu?

Catatan: dataset tidak memiliki data retur, sehingga ulasan buruk dipakai sebagai
indikator ketidakpuasan produk atau layanan.

## Dataset

Brazilian E-Commerce Public Dataset by Olist (Kaggle), lisensi CC BY-NC-SA 4.0.
https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

## Arsitektur

CSV Kaggle -> BigQuery `bronze` (data mentah) -> `silver` (bersih) -> `gold`
(skema bintang dan tabel agregat) -> BigQuery ML (prediksi) -> Looker Studio.

## Struktur folder

| Folder | Isi | Pertemuan |
|---|---|---|
| `01_bronze` | Cek tabel Bronze (jumlah baris, skema) | 11 |
| `02_silver` | Pembuatan tabel Silver | 11 |
| `03_cdc` | ETL inkremental (upsert) dan `fact_sales` | 9 |
| `04_optimasi` | Partisi, cluster, dan uji *bytes processed* | 10 |
| `05_gold` | Dimensi Gold dan `fact_reviews` | 11 |
| `06_keamanan` | View bermasking data pelanggan | 12 |
| `07_olap` | `ROLLUP` dan window function | 13 |
| `08_ml` | BigQuery ML, tabel agregat, dan [panduan dashboard](./08_ml/10_panduan_looker_studio.md) | 14 |

## Urutan menjalankan

1. Buat dataset `bronze`, `silver`, `gold` di BigQuery (lokasi sama, misalnya `US`).
2. Unggah CSV Olist ke dataset `bronze` (tabel: `orders`, `order_items`,
   `customers`, `products`, `sellers`, `order_reviews`, `category_translation`).
   Khusus `order_reviews`, aktifkan opsi **Quoted newlines**.
3. Jalankan skrip berurutan: `01_bronze`, `02_silver`, `05_gold`, `03_cdc`,
   `04_optimasi`, `06_keamanan`, `07_olap`, `08_ml`.
4. Jalankan satu blok query per kali (sorot blok lalu klik **Run**).

Skrip tidak memuat Project ID, sehingga memakai project yang sedang aktif.

## Catatan teknis

- **MERGE di Sandbox.** Perintah `MERGE` ditolak di BigQuery Sandbox (DML butuh
  billing). Upsert inkremental dilakukan dengan `CREATE OR REPLACE TABLE ... UNION ALL`
  dan hasilnya idempoten. Skrip `MERGE` asli ada sebagai komentar di
  `03_cdc/03_etl_inkremental.sql`.
- **Data benchmark sintetis.** Tabel `fact_sales_big` adalah data fakta yang digandakan
  100 kali khusus uji partisi. Tanggal tabel terpartisi digeser +11 tahun karena
  Sandbox menghapus partisi yang lebih tua dari 60 hari.
- **Kedaluwarsa Sandbox.** Tabel dan model di Sandbox kedaluwarsa setelah 60 hari.
  Jalankan ulang skrip dari repositori ini untuk membuatnya kembali.
- **Data.** 2016 sangat sedikit dan 2018 berakhir di awal September, sehingga analisis
  tren dibatasi pada 2017 dan Januari-Agustus 2018.

## Hasil model (data uji 2018)

Regresi logistik: precision 0,428, recall 0,650, accuracy 0,594, F1 0,516,
ROC AUC 0,654.

## Dashboard (Looker Studio)

Panduan pembuatan dashboard dapat dilihat pada [`08_ml/10_panduan_looker_studio.md`](./08_ml/10_panduan_looker_studio.md).

- Dashboard Olist E-Commerce (penjualan): https://datastudio.google.com/reporting/32d31cb7-4db5-45a4-9264-c9c41cfc5631
- Risiko Ulasan Buruk (prediksi): https://datastudio.google.com/reporting/9ce8e413-6e00-4aa1-987a-830fa99a45fb


## Anggota kelompok

| Nama | NIM |
|---|---|
| Alfiatur Rofiqoh | H1D025055 |
| Alika Salsabila | H1D025071 |
| Revina Albaini Nur Islami | H1D025073 |
| Keisya Diva Fadillah | H1D025077 |