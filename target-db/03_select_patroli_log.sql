SELECT id, petugas_id, lokasi, detail_atribut, waktu_catatan
FROM patroli_log
ORDER BY waktu_catatan DESC, id DESC;

SELECT id, petugas_id, lokasi, waktu_catatan
FROM patroli_log
WHERE lokasi ILIKE '%Sektor A%';
