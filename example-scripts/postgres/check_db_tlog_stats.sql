/* PostgreSQL equivalent of MSSQL check_db_tlog_stats.sql — WAL statistics */
SELECT d.datname AS "DBNAME", pg_size_pretty(pg_database_size(d.datname)) AS database_size,
    (SELECT COUNT(*) FROM pg_ls_waldir()) AS total_wal_files,
    (SELECT pg_size_pretty(SUM(size)::BIGINT) FROM pg_ls_waldir()) AS total_wal_size,
    current_setting('wal_level') AS wal_level, current_setting('archive_mode') AS archive_mode,
    current_setting('max_wal_size') AS max_wal_size, current_setting('min_wal_size') AS min_wal_size,
    pg_current_wal_lsn() AS current_wal_lsn, pg_current_wal_insert_lsn() AS current_wal_insert_lsn, NOW() AS runtime
FROM pg_database d WHERE d.datistemplate = false;
