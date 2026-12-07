# Performance and Trade-off — Praktikum 14

Kelompok 1 — Proyek SIPATROLI HUTAN
Anggota: Ahmad Mujadid Musyafi'I (264311031), Fairuz Nadhir R. (264311040), Nila Ayunisa (264311053)

- DBMS utama: MySQL/MariaDB
- DBMS tambahan: TimescaleDB (ekstensi PostgreSQL 18.6), kategori Time Series Database
- Bagian yang diuji: tabel `patroli_log` (hypertable) pada database `nongko_ijo_backup`

Catatan: pengujian dijalankan di PostgreSQL/TimescaleDB, sehingga keluaran EXPLAIN berupa jenis scan, cost, rows, dan width, bukan kolom `type`, `possible_keys`, `key`, dan `Extra` milik MySQL. Konsep analisisnya sama.

## 1. Optimisasi query

### Kebutuhan query
Menampilkan catatan patroli pada satu hari (11 November 2026) dan merekap jumlah log per lokasi pada hari yang sama.

### Query awal
```sql
SELECT * FROM patroli_log
WHERE waktu_catatan BETWEEN '2026-11-11 00:00:00' AND '2026-11-11 23:59:59';
```
Hasil: 2 baris (id 1 Hutan Pinus Sektor A, id 2 Hutan Pinus Sektor B).

### Query setelah optimisasi
```sql
CREATE INDEX IF NOT EXISTS idx_patroli_log_waktu_catatan ON patroli_log (waktu_catatan);

SELECT id, lokasi, waktu_catatan FROM patroli_log
WHERE waktu_catatan BETWEEN '2026-11-11 00:00:00' AND '2026-11-11 23:59:59';
```

### Perbandingan pada data asli (2 baris)

| Indikator | Sebelum | Sesudah |
|---|---|---|
| Access type | Seq Scan on `_hyper_1_1_chunk` | Seq Scan on `_hyper_1_1_chunk` |
| Estimasi rows | 1 | 1 |
| Estimasi cost | 0.00..1.03 | 0.00..1.03 |
| Width | 266 | 230 |
| Indeks | Indeks bawaan TimescaleDB ada, tidak dipilih | `idx_patroli_log_waktu_catatan` dibuat, tidak dipilih |

Satu-satunya perubahan terukur adalah width turun dari 266 ke 230 karena hanya tiga kolom yang diambil. Seq Scan tetap dipilih karena chunk hanya berisi 2 baris, sehingga membaca seluruh baris lebih murah bagi optimizer daripada menelusuri indeks. Rows=1 hanya estimasi (hasil sebenarnya 2 baris).

### Pengujian pada data uji 50.000 baris
Data uji ditambahkan ke `patroli_log`, lalu `ANALYZE` dan `EXPLAIN ANALYZE` dijalankan. Pembanding dibuat dengan menghapus indeks buatan (`DROP INDEX`) lalu menjalankan query yang sama.

| Indikator | Tanpa `idx_patroli_log_waktu_catatan` | Dengan `idx_patroli_log_waktu_catatan` |
|---|---|---|
| Access type | Bitmap Heap Scan + Bitmap Index Scan | Bitmap Heap Scan + Bitmap Index Scan |
| Indeks digunakan | Indeks bawaan TimescaleDB (`patroli_log_waktu_catatan_idx`) | `idx_patroli_log_waktu_catatan` |
| Estimasi rows / aktual | 7 / 2 | 7 / 2 |
| Estimasi cost | 4.35..24.75 | 4.35..24.75 |
| Actual time (node) | 0.204..0.206 ms | 0.081..0.082 ms |
| Planning time | 15.958 ms | 0.830 ms |
| Execution time | 1.056 ms | 0.111 ms |
| Buffers (planning) | shared hit=159 read=6 | shared hit=89 |

### Analisis
- Rencana eksekusi sebelum dan sesudah indeks buatan sama. Setelah indeks buatan dihapus, optimizer tetap memakai indeks, yaitu indeks bawaan TimescaleDB yang dibuat otomatis saat tabel dijadikan hypertable. Indeks buatan sendiri redundan untuk query ini.
- Selisih waktu tidak dapat dianggap manfaat indeks. Pengukuran tanpa indeks buatan mencatat `read=6` pada tahap planning (data dibaca dari disk, cache belum hangat), sedangkan pengukuran dengan indeks seluruhnya `hit`. Masing-masing hanya diukur satu kali.
- Data uji tersebar sampai 10 November 2026, sehingga query untuk 11 November tetap mengembalikan 2 baris.
- Kesimpulan: query tidak boleh dinyatakan lebih cepat hanya dari selisih waktu satu kali pengukuran atau dari estimasi rows. Perbaikan yang terbukti hanyalah pengurangan kolom (width 266 menjadi 230).

## 2. Pengujian transaksi

Pengujian memakai tabel sementara `patroli_log_uji` (salinan 2 baris), sehingga data asli `patroli_log` tidak berubah.

| Skenario | Operasi | Hasil |
|---|---|---|
| Transaksi berhasil | UPDATE + COMMIT | Nilai "Uji Commit" tersimpan setelah COMMIT |
| Transaksi dibatalkan | UPDATE + ROLLBACK | Di dalam transaksi nilai tampak berubah, setelah ROLLBACK kembali ke "Uji Commit" |
| Beberapa operasi | Beberapa perubahan + COMMIT | [TODO: isi hasil aktual dari `evidence/transaction/03-multi-operasi-commit.png`] |

Hasil menunjukkan atomicity (perubahan dibatalkan sepenuhnya saat ROLLBACK) dan durability (perubahan yang sudah di-COMMIT tetap ada).

## 3. Trade-off penggunaan DBMS tambahan

| Aspek | Analisis |
|---|---|
| Workload yang ditangani TimescaleDB | Penyisipan catatan patroli berkala (append-heavy) dan analisis berbasis waktu, misalnya log per hari atau per rentang waktu |
| Keunggulan dibanding MySQL | Partisi otomatis berdasarkan waktu (chunk), `time_bucket()` untuk agregasi per rentang waktu, indeks pada `waktu_catatan`, dan tetap memakai SQL |
| Keterbatasan | Primary key wajib memuat kolom waktu (PK gabungan `id` dan `waktu_catatan`), update dan delete bukan fokus utama, beban operasional bertambah karena memelihara dua DBMS, keunggulan performa baru terasa pada data berskala besar |
| Data yang tetap di MySQL | Data transaksional dan referensial: produk, kategori, katalog_produk, laporan, rekap_laporan, serta data utama pengguna dan petugas |
| Alasan pembagian | Log patroli berbentuk deret waktu dan terus bertambah, cocok di TimescaleDB. Data lain tidak berbentuk deret waktu dan memerlukan pembaruan relasional, sehingga tetap di MySQL. Aplikasi menghubungkan keduanya melalui `petugas_id` |

Keputusan arsitektur: MySQL/MariaDB tetap menjadi basis data utama, sedangkan riwayat catatan patroli (`patroli_log`) dikelola TimescaleDB (Polyglot Persistence).

## 4. Daftar bukti

Lokasi file bukti di folder `evidence/`:

| Folder | File | Isi |
|---|---|---|
| `explain-before/` | `01-query-awal-select-star.png` | Hasil query awal |
| | `02-query-agregasi.png` | Hasil query agregasi GROUP BY |
| | `03-explain-sebelum-optimisasi.png` | EXPLAIN sebelum optimisasi (2 baris) |
| | `04-explain-analyze-tanpa-indeks-buatan-script.jpeg` | Script DROP INDEX dan EXPLAIN ANALYZE |
| | `05-explain-analyze-tanpa-indeks-buatan-hasil.jpeg` | Hasil EXPLAIN ANALYZE tanpa indeks buatan |
| | `06-explain-analyze-tanpa-indeks-buatan-detail.png` | Detail node (actual time 0.204..0.206) |
| `explain-after/` | `01-buat-indeks-explain-sesudah.png` | Pembuatan indeks dan EXPLAIN sesudah optimisasi (2 baris) |
| | `02-data-uji-50000-script.jpeg` | Script INSERT 50.000 baris, ANALYZE, EXPLAIN ANALYZE |
| | `03-explain-analyze-sesudah-indeks-hasil.jpeg` | Hasil EXPLAIN ANALYZE dengan indeks (execution 0.111 ms) |
| | `04-explain-analyze-sesudah-indeks-detail.png` | Detail node (actual time 0.081..0.082) |
| `transaction/` | `01-commit-rollback.png` | Pengujian COMMIT dan ROLLBACK |
| | `02-create-temp-table-uji.png` | Pembuatan `patroli_log_uji` (Updated Rows: 2) |
| | `03-multi-operasi-commit.png` | Beberapa operasi + COMMIT |
