/* PostgreSQL equivalent of MSSQL check_db_tlog_internals.sql — WAL file details */
SELECT w.name AS wal_file_name, pg_size_pretty(w.size) AS wal_file_size, w.size AS wal_file_size_bytes,
    w.modification AS last_modified, pg_current_wal_lsn() AS current_wal_lsn,
    current_setting('wal_segment_size') AS wal_segment_size, NOW() AS runtime
FROM pg_ls_waldir() w ORDER BY w.modification DESC;
