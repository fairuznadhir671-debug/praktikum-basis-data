BEGIN;
INSERT INTO patroli_log (petugas_id, lokasi, detail_atribut, waktu_catatan)
VALUES (
    109,
    'Hutan Pinus Sektor C',
    '{"suhu": 26.8, "kelembapan": 76, "kondisi_cuaca": "Cerah", "catatan_khusus": "Demo CRUD Modul 15"}',
    '2026-11-11 04:15:00'
);
COMMIT;

SELECT id, petugas_id, lokasi, detail_atribut, waktu_catatan
FROM patroli_log
WHERE petugas_id = 109 AND waktu_catatan = '2026-11-11 04:15:00';
