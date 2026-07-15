/* Oracle equivalent of MSSQL get_log_space_usage_by_transaction.sql */
SELECT s.SID AS "session_id", t.START_DATE AS "transaction_begin_time",
    ROUND((SYSDATE - t.START_DATE) * 86400) AS "tran_run_time_seconds",
    s.SCHEMANAME AS "DB_Name", s.USERNAME AS "Login", s.MACHINE AS "Hostname", s.STATUS,
    s.EVENT AS "LastWaitType", q.SQL_TEXT AS "Text",
    t.USED_UBLK * (SELECT VALUE FROM V$PARAMETER WHERE NAME = 'db_block_size') / 1024 AS "undo_space_used_kb",
    t.USED_UREC AS "undo_records", t.LOG_IO AS "log_io", t.PHY_IO AS "phy_io", SYSDATE AS runtime
FROM V$TRANSACTION t JOIN V$SESSION s ON t.SES_ADDR = s.SADDR
LEFT JOIN V$SQL q ON s.SQL_ID = q.SQL_ID AND s.SQL_CHILD_NUMBER = q.CHILD_NUMBER ORDER BY t.START_DATE ASC;
/
