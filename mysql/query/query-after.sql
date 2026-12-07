-- [AFTER-1] Query detail laporan patroli aktif pada rentang waktu tertentu
-- Perubahan : Mengganti SELECT * dengan proyeksi kolom yang dibutuhkan saja,
--             menggunakan INNER JOIN, serta mempertahankan rentang waktu SARGable
--             agar dapat memanfaatkan indeks komposit pada (status_laporan, waktu_lapor).
EXPLAIN
SELECT
    lp.id_laporan,
    lp.waktu_lapor,
    lp.status_laporan,
    lp.kategori_kejadian,
    pp.nama_petugas,
    zh.nama_zona
FROM laporan_patroli lp
INNER JOIN petugas_patroli pp ON lp.id_petugas = pp.id_petugas
INNER JOIN zona_hutan zh ON lp.id_zona = zh.id_zona
WHERE lp.status_laporan = 'OPEN'
  AND lp.waktu_lapor >= '2026-10-01 00:00:00'
  AND lp.waktu_lapor < '2026-12-01 00:00:00'
ORDER BY lp.waktu_lapor DESC;

-- [AFTER-2] Query rekap jumlah laporan per zona & kategori kejadian
-- Perubahan : Mengubah filter DATE(lp.waktu_lapor) menjadi rentang waktu langsung
--             (SARGable) agar indeks pada waktu_lapor bisa digunakan.
EXPLAIN
SELECT
    zh.nama_zona,
    lp.kategori_kejadian,
    COUNT(lp.id_laporan) AS total_laporan
FROM laporan_patroli lp
INNER JOIN zona_hutan zh ON lp.id_zona = zh.id_zona
WHERE lp.waktu_lapor >= '2026-10-01 00:00:00'
  AND lp.waktu_lapor < '2026-12-01 00:00:00'
GROUP BY zh.nama_zona, lp.kategori_kejadian
ORDER BY total_laporan DESC;
