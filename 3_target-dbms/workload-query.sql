-- Agregasi harian berbasis time_bucket
SELECT time_bucket('1 day', waktu_catatan) AS hari,
       count(*) AS jumlah_log
FROM patroli_log
GROUP BY hari
ORDER BY hari DESC;

-- Analisis rencana eksekusi dan chunk pruning/scan
EXPLAIN ANALYZE
SELECT time_bucket('1 day', waktu_catatan) AS hari,
       count(*) AS jumlah_log
FROM patroli_log
GROUP BY hari
ORDER BY hari DESC;