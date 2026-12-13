-- ============================================================================
-- File        : 03_select_patroli_log.sql
-- Proyek      : SIPATROLI HUTAN (Unjuk Kerja SELECT Modul 15)
-- Database    : nongko_ijo_backup (PostgreSQL / TimescaleDB)
-- ============================================================================

-- 1. SELECT awal (cek data eksisting & filter lokasi/waktu)
SELECT id, petugas_id, lokasi, detail_atribut, waktu_catatan
FROM patroli_log
ORDER BY waktu_catatan DESC, id DESC;

SELECT id, petugas_id, lokasi, waktu_catatan
FROM patroli_log
WHERE lokasi ILIKE '%Sektor A%';