/* PostgreSQL equivalent of MSSQL check_blocked_sessions.sql */
SELECT blocked.pid AS session_id, blocked.state AS status, blocked.datname AS "DBName",
    blocking.pid AS blocking_session_id, blocked.wait_event_type AS wait_type, blocked.wait_event AS wait_resource,
    EXTRACT(EPOCH FROM (NOW() - blocked.query_start))::NUMERIC(12,1) AS "SecondsBlocked",
    EXTRACT(EPOCH FROM (NOW() - blocked.xact_start))::NUMERIC(12,1) AS "TimeElapsedInSeconds",
    blocked.backend_start AS login_time, blocked.query_start AS start_time, blocked.query AS statement_text,
    'PID ' || blocking.pid || ' has been blocking ' || blocked.pid || ' for ' || EXTRACT(EPOCH FROM (NOW() - blocked.query_start))::INT || ' seconds.' AS "Message",
    NOW() AS runtime
FROM pg_locks bl JOIN pg_stat_activity blocked ON bl.pid = blocked.pid
JOIN pg_locks kl ON bl.transactionid = kl.transactionid AND bl.pid != kl.pid
JOIN pg_stat_activity blocking ON kl.pid = blocking.pid
WHERE NOT bl.granted;
