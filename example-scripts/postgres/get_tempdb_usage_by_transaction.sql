/* PostgreSQL equivalent of MSSQL get_tempdb_usage_by_transaction.sql */
SELECT sa.pid AS "session_id", sa.usename AS "login_name", sa.state AS "status", sa.datname AS "DBName",
    COALESCE(sa.client_hostname, sa.client_addr::TEXT, '') AS "host",
    t.temp_files AS "temp_files_created", pg_size_pretty(t.temp_bytes) AS "temp_space_used",
    t.temp_bytes, sa.query AS "query_text", NOW() AS runtime
FROM pg_stat_activity sa JOIN pg_stat_database t ON t.datname = sa.datname
WHERE sa.pid != pg_backend_pid() AND sa.state != 'idle' AND t.temp_bytes > 0
ORDER BY t.temp_bytes DESC;
