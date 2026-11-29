-- Aktivitas 3: Konversi hypertable dan verifikasi chunk
-- Jika tabel belum dikonversi menjadi hypertable:
-- SELECT create_hypertable('patroli_log', by_range('waktu_catatan'), if_not_exists => TRUE);

SELECT hypertable_name, num_chunks
FROM timescaledb_information.hypertables;

SELECT chunk_name, range_start, range_end
FROM timescaledb_information.chunks
WHERE hypertable_name = 'patroli_log';

SELECT * FROM patroli_log;