/* MySQL equivalent of MSSQL get_log_space_usage_by_transaction.sql */
SELECT t.trx_id AS transaction_id, t.trx_mysql_thread_id AS session_id, p.DB AS DB_Name,
    t.trx_started AS transaction_begin_time, TIMESTAMPDIFF(SECOND, t.trx_started, NOW()) AS tran_run_time_seconds,
    t.trx_state AS transaction_state, t.trx_rows_locked AS rows_locked, t.trx_rows_modified AS rows_modified,
    t.trx_tables_in_use AS tables_in_use, t.trx_tables_locked AS tables_locked,
    p.HOST AS Hostname, p.USER AS Login, p.COMMAND AS Status, t.trx_query AS Text, NOW() AS runtime
FROM information_schema.INNODB_TRX t JOIN information_schema.PROCESSLIST p ON t.trx_mysql_thread_id = p.ID
ORDER BY t.trx_started ASC;
