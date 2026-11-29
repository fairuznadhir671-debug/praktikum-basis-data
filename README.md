 🌲 SIPATROLI HUTAN - Sistem Pelaporan Patroli Hutan Secara Real-Time

Repositori resmi untuk Proyek Berbasis Projek (PjBL) kelompok dalam membangun sistem web geospasial berbasis pemantauan kawasan hutan (studi kasus Hutan Pinus Nongko Ijo) yang dioptimasi menggunakan teknik denormalisasi basis data.

---

## 👥 Tim Pengembang (Kelas 1B - TRPL)
* **Ahmad Mujadid Musyafi'i** (264311031)
* **Fairuz Nadhir Rahmad** (264311040)
* **Nila Ayunisa** (264311053)

---

## 🚀 Fitur Utama
1. **Pemetaan Geospasial (GIS):** Integrasi peta interaktif menggunakan Leaflet untuk menandai titik koordinat laporan.
2. **Sistem Pelaporan Mandiri:** Formulir pelaporan warga/petugas terkait kondisi lapangan (kebakaran, penebangan liar, pencemaran sampah, dll.).
3. **Optimasi Basis Data (Denormalisasi):** Penerapan tabel `rekap_laporan` untuk mempercepat performa kueri analitik dan pelaporan tanpa membebani tabel transaksional utama.
4. **Notifikasi Otomatis:** Integrasi bot Telegram untuk pelaporan insiden darurat secara real-time.

---

## 🛠️ Struktur Basis Data & Optimasi
* **Tabel `laporan`:** Menyimpan data transaksi mentah (*raw data*) secara mendetail.
* **Tabel `rekap_laporan`:** Tabel hasil denormalisasi untuk meringkas jumlah laporan per jenis masalah dan waktu kejadian terakhir guna efisiensi performa kueri.

---

# Praktikum Basis Data — Migrasi & Pengujian `patroli_log` ke TimescaleDB (SIPATROLI HUTAN)

## Ringkasan Proyek
Dokumentasi migrasi tabel `patroli_log` untuk sistem **SIPATROLI HUTAN** pada database `nongko_ijo_backup` menggunakan **PostgreSQL & TimescaleDB** di lingkungan **Ubuntu 24.04**.

## Struktur Repositori
```text
praktikum-basis-data/
│
├── mysql/
│   └── source-schema-and-data/
│
├── migration/
│   ├── extraction/
│   │   └── extract_patroli_log.sql
│   ├── transformation/
│   │   └── transform_patroli_log.sql
│   └── loading/
│       └── load_hypertable_patroli_log.sql
│
├── target-dbms/
│   ├── structure/
│   │   └── patroli_log_timescaledb.sql
│   ├── crud/
│   │   └── crud_patroli_log.sql
│   └── workload-query/
│       └── workload_time_bucket.sql
│
├── evidence/
│   └── screenshots/
│       ├── aktivitas-1-ekstraksi-data.png
│       ├── aktivitas-2-transformasi-struktur.png
│       ├── aktivitas-3-hypertable-chunk.png
│       ├── aktivitas-4-pengujian-crud.png
│       └── aktivitas-5-workload-time-bucket.png
│
└── README.md
