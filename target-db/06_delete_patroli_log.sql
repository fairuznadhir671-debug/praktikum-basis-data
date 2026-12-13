BEGIN;
DELETE FROM patroli_log
WHERE petugas_id = 109 AND waktu_catatan = '2026-11-11 04:15:00';
COMMIT;

SELECT id, petugas_id, lokasi, detail_atribut, waktu_catatan
FROM patroli_log
ORDER BY waktu_catatan DESC, id DESC;
