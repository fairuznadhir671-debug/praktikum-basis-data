-- Referensi skema & data awal patroli_log (SIPATROLI HUTAN)
CREATE TABLE IF NOT EXISTS patroli_log (
    id INT AUTO_INCREMENT PRIMARY KEY,
    petugas_id INT NOT NULL,
    lokasi VARCHAR(100) NOT NULL,
    detail_atribut TEXT,
    waktu_catatan DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO patroli_log (id, petugas_id, lokasi, detail_atribut, waktu_catatan) VALUES
(1, 101, 'Hutan Pinus Sektor A', '{"suhu": 28.5, "kelembapan": 75, "kondisi_cuaca": "Cerah", "catatan_khusus": "Aman terkendali"}', '2026-11-11 01:33:08'),
(2, 102, 'Hutan Pinus Sektor B', '{"suhu": 27.0, "kelembapan": 80, "kondisi_cuaca": "Berawan", "perangkat_darurat": true}', '2026-11-11 01:33:08');