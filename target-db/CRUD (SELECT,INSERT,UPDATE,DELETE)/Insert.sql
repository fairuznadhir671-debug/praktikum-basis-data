-- ============================================================================
-- File        : 04_insert_patroli_log.sql
-- Proyek      : SIPATROLI HUTAN (Unjuk Kerja INSERT Modul 15)
-- Database    : nongko_ijo_backup (PostgreSQL / TimescaleDB)
-- ============================================================================

-- 2. INSERT (tambah 1 baris data uji baru)
BEGIN;
INSERT INTO patroli_log (petugas_id, lokasi, detail_atribut, waktu_catatan)
VALUES (
    109,
    'Hutan Pinus Sektor C',
    '{"suhu": 26.8, "kelembapan": 76, "kondisi_cuaca": "Cerah", "catatan_khusus": "Demo CRUD Modul 15"}',
    '2026-11-11 04:15:00'
);
COMMIT;

-- Verifikasi hasil INSERT dengan SELECT
SELECT id, petugas_id, lokasi, detail_atribut, waktu_catatan
FROM patroli_log
WHERE petugas_id = 109 AND waktu_catatan = '2026-11-11 04:15:00';