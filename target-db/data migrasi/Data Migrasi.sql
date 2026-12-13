-- ============================================================================
-- 2. DATA MIGRASI DARI MYSQL/MARIADB KE POSTGRESQL + TIMESCALEDB
-- Database : nongko_ijo_backup
-- Tabel    : patroli_log
-- ============================================================================

INSERT INTO patroli_log (id, petugas_id, lokasi, detail_atribut, waktu_catatan) VALUES
(1, 101, 'Hutan Pinus Sektor A', '{"suhu": 25.4, "kelembapan": 78, "kondisi_cuaca": "Cerah"}', '2026-11-10 08:15:00'),
(2, 102, 'Hutan Pinus Sektor B', '{"suhu": 24.1, "kelembapan": 82, "kondisi_cuaca": "Berawan"}', '2026-11-10 10:30:00'),
(3, 103, 'Hutan Pinus Pos Pantau Timur', '{"suhu": 27.0, "kelembapan": 74, "kondisi_cuaca": "Cerah"}', '2026-11-10 14:00:00')
ON CONFLICT (id, waktu_catatan) DO NOTHING;

SELECT setval(
    pg_get_serial_sequence('patroli_log', 'id'),
    COALESCE((SELECT MAX(id) FROM patroli_log), 1),
    TRUE
);