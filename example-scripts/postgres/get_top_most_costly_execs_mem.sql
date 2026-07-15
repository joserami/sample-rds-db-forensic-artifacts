/* PostgreSQL equivalent of MSSQL get_top_most_costly_execs_mem.sql */
SELECT sa.pid AS "session_id", sa.usename AS "login", sa.datname AS "DBName", sa.state AS "status",
    current_setting('work_mem') AS "work_mem_setting",
    sa.query_start, EXTRACT(EPOCH FROM (NOW() - sa.query_start))::INT AS "elapsed_seconds",
    sa.query AS "query_text", NOW() AS runtime
FROM pg_stat_activity sa WHERE sa.state = 'active' AND sa.pid != pg_backend_pid()
ORDER BY sa.query_start ASC;
