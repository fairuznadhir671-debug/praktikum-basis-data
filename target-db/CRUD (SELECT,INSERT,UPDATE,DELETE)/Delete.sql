-- ============================================================================
-- File        : 06_delete_patroli_log.sql
-- Proyek      : SIPATROLI HUTAN (Unjuk Kerja DELETE Modul 15)
-- Database    : nongko_ijo_backup (PostgreSQL / TimescaleDB)
-- ============================================================================

-- 4. DELETE (hapus data uji agar database kembali bersih)
BEGIN;
DELETE FROM patroli_log
WHERE petugas_id = 109 AND waktu_catatan = '2026-11-11 04:15:00';
COMMIT;

-- Verifikasi akhir (pastikan data uji sudah terhapus & data awal utuh)
SELECT id, petugas_id, lokasi, detail_atribut, waktu_catatan
FROM patroli_log
ORDER BY waktu_catatan DESC, id DESC;