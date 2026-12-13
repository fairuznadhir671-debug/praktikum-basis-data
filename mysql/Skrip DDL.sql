CREATE DATABASE IF NOT EXISTS nongko_ijo_backup;
USE nongko_ijo_backup;

CREATE TABLE IF NOT EXISTS patroli_log (
    id INT AUTO_INCREMENT PRIMARY KEY,
    petugas_id INT NOT NULL,
    lokasi VARCHAR(100) NOT NULL,
    detail_atribut TEXT,
    waktu_catatan DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);