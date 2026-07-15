/* PostgreSQL equivalent of MSSQL get_sessions.sql */
SELECT pid AS "SPID",
    COALESCE((SELECT bl.pid FROM pg_locks blocked JOIN pg_locks bl ON blocked.transactionid = bl.transactionid AND blocked.pid != bl.pid WHERE blocked.pid = sa.pid AND NOT blocked.granted LIMIT 1), 0) AS "BlkBy",
    EXTRACT(DAY FROM (NOW() - sa.query_start))::INT || ':' || TO_CHAR((NOW() - sa.query_start), 'HH24:MI:SS') AS "D:HH:MM:SS",
    sa.state AS "STATUS", sa.usename AS "Login",
    COALESCE(sa.client_hostname, sa.client_addr::TEXT, '') AS "Host",
    sa.application_name AS "ProgramName", sa.datname AS "DBName",
    sa.wait_event_type || ': ' || sa.wait_event AS "LastWaitType",
    sa.query_start AS "StartTime", sa.query AS "SQLStatement",
    sa.client_addr::TEXT AS "ClientAddress", sa.backend_type AS "BackendType", NOW() AS runtime
FROM pg_stat_activity sa
WHERE sa.pid != pg_backend_pid() AND sa.state != 'idle' AND sa.backend_type = 'client backend'
ORDER BY sa.pid ASC;
