-- Aktivitas 2: Pemetaan struktur & composite primary key (id, waktu_catatan)
\d patroli_log

-- Jika primary key masih (id) tunggal, gunakan urutan berikut:
-- ALTER TABLE patroli_log DROP CONSTRAINT patroli_log_pkey;
-- ALTER TABLE patroli_log ADD PRIMARY KEY (id, waktu_catatan);