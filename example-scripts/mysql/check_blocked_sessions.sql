/* MySQL equivalent of MSSQL check_blocked_sessions.sql */
SELECT w.waiting_pid AS session_id, rt.trx_state AS status, w.waiting_pid AS thread_id,
    w.blocking_pid AS blocking_session_id, w.wait_started AS wait_start_time,
    w.wait_age_secs AS SecondsBlocked,
    TIMESTAMPDIFF(SECOND, rt.trx_started, NOW()) AS TimeElapsedInSeconds,
    w.blocking_pid AS blocking_thread_id, w.waiting_query AS statement_text, w.blocking_query AS blocking_statement_text,
    CONCAT('Thread ', w.blocking_pid, ' has been blocking ', w.waiting_pid, ' for ', w.wait_age_secs, ' seconds.') AS Message,
    NOW() AS runtime
FROM sys.innodb_lock_waits w
JOIN information_schema.INNODB_TRX rt ON w.waiting_trx_id = rt.trx_id
JOIN information_schema.INNODB_TRX bt ON w.blocking_trx_id = bt.trx_id;
