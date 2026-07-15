/* MySQL equivalent of MSSQL check_db_tlog_stats.sql — redo/binlog stats */
SELECT @@innodb_log_file_size AS innodb_log_file_size_bytes,
    ROUND(@@innodb_log_file_size / 1024 / 1024, 2) AS innodb_log_file_size_mb,
    @@innodb_log_files_in_group AS innodb_log_files_in_group,
    ROUND((@@innodb_log_file_size * @@innodb_log_files_in_group) / 1024 / 1024, 2) AS total_redo_log_size_mb,
    @@log_bin AS binary_log_enabled, @@binlog_format AS binlog_format,
    @@sync_binlog AS sync_binlog, @@innodb_flush_log_at_trx_commit AS flush_log_at_trx_commit, NOW() AS runtime;
