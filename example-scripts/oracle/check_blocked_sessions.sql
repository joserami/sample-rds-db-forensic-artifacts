/* Oracle equivalent of MSSQL check_blocked_sessions.sql */
SELECT s.SID AS session_id, s.STATUS AS status, s.SCHEMANAME AS "DBName", bs.SID AS blocking_session_id,
    s.EVENT AS wait_type, s.P1TEXT || '=' || s.P1 || ', ' || s.P2TEXT || '=' || s.P2 AS wait_resource,
    s.SECONDS_IN_WAIT AS "SecondsBlocked", ROUND((SYSDATE - s.LOGON_TIME) * 86400, 1) AS "TimeElapsedInSeconds",
    s.LOGON_TIME AS login_time, s.SQL_EXEC_START AS start_time, q.SQL_TEXT AS statement_text,
    'SID ' || bs.SID || ' has been blocking ' || s.SID || ' for ' || s.SECONDS_IN_WAIT || ' seconds.' AS "Message",
    SYSDATE AS runtime
FROM V$SESSION s JOIN V$SESSION bs ON s.BLOCKING_SESSION = bs.SID
LEFT JOIN V$SQL q ON s.SQL_ID = q.SQL_ID AND s.SQL_CHILD_NUMBER = q.CHILD_NUMBER
WHERE s.BLOCKING_SESSION IS NOT NULL;
/
