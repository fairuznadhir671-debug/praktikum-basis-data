SIPATROLI HUTAN — Implementasi & Uji Kinerja Basis Data (MySQL & TimescaleDB)Repositori/dokumentasi ini merangkum perancangan struktur basis data, pemetaan skema lintas-DBMS, serta skenario pengujian operasi CRUD langsung (Live Hands-On) untuk sistem pemantauan dan pelaporan patroli hutan (SIPATROLI HUTAN).1. Gambaran Umum Sistem & Proses BisnisProses Bisnis UtamaPelaporan & Pemantauan Kejadian Patroli Hutan — Petugas patroli lapangan mencatat kejadian di kawasan hutan (seperti titik asap/kebakaran, pencurian kayu, atau sampah) lengkap dengan koordinat lokasi, dokumentasi foto, dan waktu kejadian. Admin/pengelola memantau data tersebut untuk verifikasi, pembaruan status penanganan, dan analisis deret waktu (time-series).Aktor PenggunaPelapor / Petugas Patroli Lapangan: Menginput data laporan kejadian saat patroli berlangsung.Admin / Pengelola Sistem: Memantau laporan masuk, memperbarui keterangan/status penanganan, serta mengelola data referensi kategori.Aturan Bisnis (Business Rules)Setiap laporan kejadian wajib memiliki informasi waktu (waktu_kejadian dan created_at) serta jenis_masalah agar kronologi dan penanganannya dapat dilacak secara akurat.Setiap referensi kategori pada transaksi laporan harus mengacu pada entri valid yang terdaftar pada tabel master kategori guna mencegah orphan record.2. Arsitektur & Pemetaan Skema Basis DataSistem menggunakan dua lingkungan basis data:DBMS Sumber (OLTP): MySQL / MariaDB (nongko_ijo)DBMS Tujuan (Time-Series / Backup Analitik): PostgreSQL dengan ekstensi TimescaleDB (nongko_ijo_backup, schema public)Struktur Tabel & Pemetaan Tipe DataA. Tabel kategori (Master Referensi)KolomMySQL (nongko_ijo)PostgreSQL / TimescaleDB (nongko_ijo_backup)Keteranganid_kategoriINT (PK, Auto Increment)INTEGER (PK)Identitas unik kategori masalahnama_kategoriVARCHARcharacter varyingNama klasifikasi masalah (mis. Kebakaran, Pencurian Kayu, Sampah)B. Tabel laporan (Transaksi Kejadian — Hypertable pada TimescaleDB)KolomMySQL (nongko_ijo)PostgreSQL / TimescaleDB (nongko_ijo_backup)KeteranganidINT (PK, Auto Increment)INTEGER (PK)Identitas unik setiap laporan kejadianjenis_masalahVARCHARcharacter varyingKategori/jenis masalah yang dilaporkanketeranganTEXTtextUraian detail kejadian atau status penangananwaktu_kejadianDATETIME / TIMESTAMPtimestamp without time zoneWaktu kejadian di lapangan (kunci partisi hypertable)latitudeVARCHARcharacter varyingKoordinat garis lintang lokasi kejadianlongitudeVARCHARcharacter varyingKoordinat garis bujur lokasi kejadianfotoVARCHARcharacter varyingNama/path berkas dokumentasi fotocreated_atDATETIME / TIMESTAMPtimestamp without time zoneWaktu pencatatan data ke sistem3. Panduan Uji Kinerja Operasi CRUDSeluruh skenario berikut dijalankan menggunakan DBeaver (blok per blok dengan Ctrl + Enter) maupun phpMyAdmin.Skenario 1: Operasi SELECT dengan Relasi (JOIN) & Filter (WHERE)MySQL / MariaDB:SELECT l.id,
       l.jenis_masalah,
       k.nama_kategori,
       l.keterangan,
       l.waktu_kejadian,
       l.latitude,
       l.longitude
FROM laporan l
LEFT JOIN kategori k
       ON LOWER(l.jenis_masalah) = LOWER(k.nama_kategori)
WHERE LOWER(l.jenis_masalah) LIKE '%kebakaran%'
   OR LOWER(l.keterangan) LIKE '%demo%'
ORDER BY l.waktu_kejadian DESC;
PostgreSQL / TimescaleDB:SELECT l.id,
       l.jenis_masalah,
       k.nama_kategori,
       l.keterangan,
       l.waktu_kejadian,
       l.latitude,
       l.longitude
FROM laporan l
LEFT JOIN kategori k
       ON LOWER(l.jenis_masalah) = LOWER(k.nama_kategori)
WHERE l.jenis_masalah ILIKE '%kebakaran%'
   OR l.keterangan ILIKE '%demo%'
ORDER BY l.waktu_kejadian DESC;
Skenario 2: Operasi INSERT & Validasi Data BaruMySQL / MariaDB:INSERT INTO laporan (
    jenis_masalah,
    keterangan,
    waktu_kejadian,
    latitude,
    longitude,
    foto,
    created_at
)
VALUES (
    'Kebakaran',
    'DEMO_TEST_001 - Titik asap terpantau saat uji demo',
    NOW(),
    '-7.6450',
    '111.5200',
    'demo_test_001.jpg',
    NOW()
);

SELECT * FROM laporan WHERE id = LAST_INSERT_ID();
PostgreSQL / TimescaleDB:
(Pastikan id diisi dengan nilai MAX(id) + 1, contoh: 23 jika MAX(id) saat ini adalah 22)INSERT INTO laporan (
    id,
    jenis_masalah,
    keterangan,
    waktu_kejadian,
    latitude,
    longitude,
    foto,
    created_at
)
VALUES (
    23,
    'Kebakaran',
    'DEMO_TEST_001 - Titik asap terpantau saat uji demo',
    NOW()::timestamp without time zone,
    '-7.6450',
    '111.5200',
    'demo_test_001.jpg',
    NOW()::timestamp without time zone
)
RETURNING *;
Skenario 3: Operasi UPDATE & DELETE TerkendaliMySQL / MariaDB:-- 1. Pembaruan data uji
UPDATE laporan
SET keterangan = 'DEMO_TEST_001 - Status diperbarui saat demo'
WHERE id = 23
  AND keterangan LIKE 'DEMO_TEST_001%';

-- 2. Verifikasi hasil pembaruan
SELECT id, jenis_masalah, keterangan
FROM laporan
WHERE id = 23;

-- 3. Penghapusan terkendali data uji
DELETE FROM laporan
WHERE id = 23
  AND keterangan LIKE 'DEMO_TEST_001%';
PostgreSQL / TimescaleDB:-- 1. Pembaruan data uji
UPDATE laporan
SET keterangan = 'DEMO_TEST_001 - Status diperbarui saat demo'
WHERE id = 23
  AND keterangan LIKE 'DEMO_TEST_001%'
RETURNING *;

-- 2. Penghapusan terkendali data uji
DELETE FROM laporan
WHERE id = 23
  AND keterangan LIKE 'DEMO_TEST_001%'
RETURNING *;
4. Catatan Teknis (Troubleshooting)Duplicate Key (23505 / laporan_pkey) di PostgreSQL: Jika kolom id tidak menggunakan sequence otomatis atau sequence tertinggal dari data migrasi, periksa nilai tertinggi dengan SELECT COALESCE(MAX(id), 0) FROM laporan; lalu gunakan MAX(id) + 1 saat melakukan INSERT uji coba.Eksekusi Per Blok di DBeaver: Pisahkan setiap kueri dengan tanda titik koma (;) dan baris kosong, lalu tekan Ctrl + Enter untuk menjalankan hanya satu perintah aktif tanpa mengeksekusi seluruh skrip sekaligus.
