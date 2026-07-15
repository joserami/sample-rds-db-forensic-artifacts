/* PostgreSQL equivalent of MSSQL get_log_space_usage_by_transaction.sql */
SELECT sa.pid AS "session_id", sa.xact_start AS "transaction_begin_time",
    EXTRACT(EPOCH FROM (NOW() - sa.xact_start))::INT AS "tran_run_time_seconds",
    sa.datname AS "DB_Name", sa.usename AS "Login", sa.client_hostname AS "Hostname",
    sa.state AS "Status", sa.wait_event_type AS "LastWaitType", sa.query AS "Text", NOW() AS runtime
FROM pg_stat_activity sa
WHERE sa.xact_start IS NOT NULL AND sa.state != 'idle' AND sa.pid != pg_backend_pid()
ORDER BY sa.xact_start ASC;
