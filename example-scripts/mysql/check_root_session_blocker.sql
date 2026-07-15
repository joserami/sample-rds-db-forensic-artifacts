/* MySQL equivalent of MSSQL check_root_session_blocker.sql */
SELECT bt.trx_mysql_thread_id AS session_id, bt.trx_state AS status, bt.trx_started AS start_time,
    bt.trx_query AS statement_text, bt.trx_rows_locked AS rows_locked, bt.trx_rows_modified AS rows_modified,
    TIMESTAMPDIFF(SECOND, bt.trx_started, NOW()) AS TimeElapsedInSeconds,
    CONCAT('Thread ', bt.trx_mysql_thread_id, ' is a root blocker.') AS Message, NOW() AS runtime
FROM information_schema.INNODB_TRX bt
WHERE bt.trx_id IN (SELECT DISTINCT w.blocking_trx_id FROM sys.innodb_lock_waits w)
AND bt.trx_id NOT IN (SELECT DISTINCT w.waiting_trx_id FROM sys.innodb_lock_waits w);
