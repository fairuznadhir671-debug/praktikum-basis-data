BEGIN;
UPDATE patroli_log
SET
    lokasi = 'Hutan Pinus Pos Pantau Barat',
    detail_atribut = '{"suhu": 25.9, "kelembapan": 80, "kondisi_cuaca": "Berawan", "catatan_khusus": "Status terupdate saat demo"}'
WHERE petugas_id = 109 AND waktu_catatan = '2026-11-11 04:15:00';
COMMIT;

SELECT id, petugas_id, lokasi, detail_atribut, waktu_catatan
FROM patroli_log
WHERE petugas_id = 109 AND waktu_catatan = '2026-11-11 04:15:00';
