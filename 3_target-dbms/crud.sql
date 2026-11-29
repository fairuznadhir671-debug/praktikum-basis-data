-- Aktivitas 4: Pengujian CRUD
-- 1. CREATE
INSERT INTO patroli_log (petugas_id, lokasi, detail_atribut, waktu_catatan)
VALUES (103, 'Hutan Pinus Sektor C', '{"suhu": 26.5, "kelembapan": 78, "kondisi_cuaca": "Cerah"}', '2026-11-11 03:00:00');

-- 2. READ
SELECT id, petugas_id, lokasi, waktu_catatan
FROM patroli_log
ORDER BY waktu_catatan DESC, id DESC;

-- 3. UPDATE
UPDATE patroli_log
SET lokasi = 'Hutan Pinus Pos Pantau Barat'
WHERE petugas_id = 103 AND waktu_catatan = '2026-11-11 03:00:00';

-- 4. DELETE (bersihkan baris uji)
DELETE FROM patroli_log
WHERE petugas_id = 103 AND waktu_catatan = '2026-11-11 03:00:00';

-- Aktivitas 5: Validasi akhir setelah pengujian CRUD
SELECT count(*) AS total_akhir FROM patroli_log;