-- ----------------------------------------------------------------------------
-- 1. Uji Transaksi Sukses (COMMIT)
--    Skenario: Pencatatan laporan patroli baru & pembaruan status/waktu patroli
--              petugas secara atomik (semua tersimpan bersama).
-- ----------------------------------------------------------------------------
START TRANSACTION;

INSERT INTO laporan_patroli (
    id_petugas,
    id_zona,
    kategori_kejadian,
    status_laporan,
    waktu_lapor,
    keterangan
) VALUES (
    1,
    1,
    'Pemantauan Rutin',
    'OPEN',
    NOW(),
    'Patroli pagi jalur utama kawasan hutan'
);

UPDATE petugas_patroli
SET status_bertugas = 'PATROLI'
WHERE id_petugas = 1;

COMMIT;

-- Cek hasil COMMIT
SELECT * FROM laporan_patroli ORDER BY id_laporan DESC LIMIT 5;
SELECT id_petugas, nama_petugas, status_bertugas FROM petugas_patroli WHERE id_petugas = 1;


-- ----------------------------------------------------------------------------
-- 2. Uji Pembatalan Transaksi (ROLLBACK)
--    Skenario: Simulasi perubahan data yang dibatalkan sebelum COMMIT
--              sehingga kondisi database kembali seperti semula.
-- ----------------------------------------------------------------------------
START TRANSACTION;

UPDATE laporan_patroli
SET status_laporan = 'CLOSED'
WHERE status_laporan = 'OPEN';

-- Cek sementara di dalam transaksi (belum permanen)
SELECT id_laporan, status_laporan FROM laporan_patroli LIMIT 5;

-- Batalkan seluruh perubahan dalam transaksi ini
ROLLBACK;

-- Cek setelah ROLLBACK (status harus kembali seperti sebelum transaksi)
SELECT id_laporan, status_laporan FROM laporan_patroli LIMIT 5;


-- ----------------------------------------------------------------------------
-- 3. Uji Isolation Level & Locking Dasar (Opsional di 2 Sesi / Tab)
--    Catatan: Jalankan di tabel ber-engine InnoDB.
-- ----------------------------------------------------------------------------
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT @@SESSION.transaction_isolation;
