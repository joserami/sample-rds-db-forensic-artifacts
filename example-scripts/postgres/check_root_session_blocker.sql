/* PostgreSQL equivalent of MSSQL check_root_session_blocker.sql */
WITH blockers AS (
    SELECT kl.pid AS blocking_pid, bl.pid AS blocked_pid
    FROM pg_locks bl JOIN pg_locks kl ON bl.transactionid = kl.transactionid AND bl.pid != kl.pid
    WHERE NOT bl.granted AND kl.granted
), root_blockers AS (
    SELECT DISTINCT b.blocking_pid FROM blockers b WHERE b.blocking_pid NOT IN (SELECT blocked_pid FROM blockers)
)
SELECT sa.pid AS session_id, sa.state AS status, sa.datname AS "DBName", 0 AS blocking_session_id,
    sa.wait_event_type AS wait_type, sa.wait_event AS wait_resource,
    EXTRACT(EPOCH FROM (NOW() - sa.query_start))::NUMERIC(12,1) AS "SecondsBlocked",
    sa.query_start AS start_time, sa.query AS statement_text,
    'PID ' || sa.pid || ' is a root blocker.' AS "Message", NOW() AS runtime
FROM root_blockers rb JOIN pg_stat_activity sa ON sa.pid = rb.blocking_pid;
