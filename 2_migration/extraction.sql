-- Aktivitas 1: Identifikasi tabel dan cek jumlah baris awal
\dt
SELECT count(*) AS total_patroli_log FROM patroli_log;
SELECT * FROM patroli_log ORDER BY waktu_catatan ASC, id ASC;