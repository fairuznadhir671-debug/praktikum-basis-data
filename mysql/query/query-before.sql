-- [BEFORE-1] Query detail laporan patroli aktif pada rentang waktu tertentu
-- Catatan: Menggunakan SELECT * dan rentang waktu tanpa indeks komposit khusus.
EXPLAIN
SELECT *
FROM laporan_patroli lp
JOIN petugas_patroli pp ON lp.id_petugas = pp.id_petugas
JOIN zona_hutan zh ON lp.id_zona = zh.id_zona
WHERE lp.status_laporan = 'OPEN'
  AND lp.waktu_lapor >= '2026-10-01 00:00:00'
  AND lp.waktu_lapor < '2026-12-01 00:00:00'
ORDER BY lp.waktu_lapor DESC;

-- [BEFORE-2] Query rekap jumlah laporan per zona & kategori kejadian
-- Catatan: Penggunaan fungsi DATE() pada kolom waktu_lapor (non-SARGable)
--          menghambat pemanfaatan indeks pada kolom tersebut.
EXPLAIN
SELECT
    zh.nama_zona,
    lp.kategori_kejadian,
    COUNT(lp.id_laporan) AS total_laporan
FROM laporan_patroli lp
LEFT JOIN zona_hutan zh ON lp.id_zona = zh.id_zona
WHERE DATE(lp.waktu_lapor) BETWEEN '2026-10-01' AND '2026-11-30'
GROUP BY zh.nama_zona, lp.kategori_kejadian
ORDER BY total_laporan DESC;
