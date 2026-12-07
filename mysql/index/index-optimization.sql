-- 1. Indeks komposit pada laporan_patroli untuk filter status + rentang waktu
--    Mendukung query detail laporan aktif berdasarkan status_laporan & waktu_lapor
CREATE INDEX idx_laporan_status_waktu
    ON laporan_patroli (status_laporan, waktu_lapor);

-- 2. Indeks pada waktu_lapor untuk query rekap rentang waktu & pengurutan
CREATE INDEX idx_laporan_waktu_lapor
    ON laporan_patroli (waktu_lapor);

-- 3. Indeks foreign key / kolom join agar JOIN antar tabel lebih efisien
CREATE INDEX idx_laporan_id_petugas
    ON laporan_patroli (id_petugas);

CREATE INDEX idx_laporan_id_zona
    ON laporan_patroli (id_zona);

-- 4. Indeks pendukung pada tabel referensi (jika belum terindeks)
CREATE INDEX idx_zona_nama_zona
    ON zona_hutan (nama_zona);

-- 5. Verifikasi daftar indeks pada tabel laporan_patroli & zona_hutan
SHOW INDEX FROM laporan_patroli;
SHOW INDEX FROM zona_hutan;
