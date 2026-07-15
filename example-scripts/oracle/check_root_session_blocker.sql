/* Oracle equivalent of MSSQL check_root_session_blocker.sql */
SELECT s.SID AS session_id, s.STATUS AS status, s.SCHEMANAME AS "DBName", 0 AS blocking_session_id,
    s.EVENT AS wait_type, s.SECONDS_IN_WAIT AS "SecondsBlocked",
    s.SQL_EXEC_START AS start_time, q.SQL_TEXT AS statement_text,
    'SID ' || s.SID || ' is a root blocker.' AS "Message", SYSDATE AS runtime
FROM V$SESSION s LEFT JOIN V$SQL q ON s.SQL_ID = q.SQL_ID AND s.SQL_CHILD_NUMBER = q.CHILD_NUMBER
WHERE s.SID IN (SELECT BLOCKING_SESSION FROM V$SESSION WHERE BLOCKING_SESSION IS NOT NULL)
AND (s.BLOCKING_SESSION IS NULL OR s.BLOCKING_SESSION = 0);
/
