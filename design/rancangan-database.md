# Rancangan Basis Data Berbasis Proses Bisnis — SIPATROLI HUTAN

## 1. Alur Proses Bisnis
Petugas melakukan patroli di kawasan Hutan Pinus Nongko Ijo, mencatat log kondisi dan lokasi ke `patroli_log`, membuat `laporan` bila ada temuan/kejadian, lalu menyusun rekapitulasi (`rekap_laporan`) dan analisis deret waktu.

## 2. Pemetaan Tabel Sumber ke Tujuan
- **Sumber (MySQL/MariaDB — `nongko_ijo_backup`):** `patroli_log`, `laporan`, `rekap_laporan` di XAMPP.
- **Tujuan (PostgreSQL + TimescaleDB — `nongko_ijo_backup`):** `patroli_log` dijadikan *hypertable* berbasis `waktu_catatan` dengan PK komposit `(id, waktu_catatan)`, indeks `patroli_log_waktu_catatan_idx`, dan validasi JSON pada `detail_atribut`.
