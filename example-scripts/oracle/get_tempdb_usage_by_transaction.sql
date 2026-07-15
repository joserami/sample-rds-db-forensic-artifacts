/* Oracle equivalent of MSSQL get_tempdb_usage_by_transaction.sql — temp tablespace usage */
SELECT s.SID AS "session_id", s.USERNAME AS "login_name", s.STATUS, s.SCHEMANAME AS "DBName",
    s.MACHINE AS "host", su.TABLESPACE AS "temp_tablespace", su.SEGTYPE AS "segment_type",
    ROUND(((su.BLOCKS * (SELECT VALUE FROM V$PARAMETER WHERE NAME = 'db_block_size')) / 1024 / 1024), 2) AS "temp_space_mb",
    q.SQL_TEXT AS "query_text", SYSDATE AS runtime
FROM V$SORT_USAGE su JOIN V$SESSION s ON su.SESSION_ADDR = s.SADDR
LEFT JOIN V$SQL q ON s.SQL_ID = q.SQL_ID AND s.SQL_CHILD_NUMBER = q.CHILD_NUMBER ORDER BY su.BLOCKS DESC;
/
