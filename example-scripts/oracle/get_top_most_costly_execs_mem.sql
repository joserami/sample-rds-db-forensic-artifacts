/* Oracle equivalent of MSSQL get_top_most_costly_execs_mem.sql — current PGA usage */
SELECT s.SID AS "session_id", s.USERNAME AS "login", s.SCHEMANAME AS "DBName", s.STATUS,
    ROUND(p.PGA_USED_MEM / 1024 / 1024, 2) AS "pga_used_mb",
    ROUND(p.PGA_ALLOC_MEM / 1024 / 1024, 2) AS "pga_alloc_mb",
    ROUND(p.PGA_MAX_MEM / 1024 / 1024, 2) AS "pga_max_mb",
    q.SQL_TEXT AS "query_text", SYSDATE AS runtime
FROM V$SESSION s JOIN V$PROCESS p ON s.PADDR = p.ADDR
LEFT JOIN V$SQL q ON s.SQL_ID = q.SQL_ID AND s.SQL_CHILD_NUMBER = q.CHILD_NUMBER
WHERE s.TYPE = 'USER' AND p.PGA_USED_MEM > 0 ORDER BY p.PGA_USED_MEM DESC FETCH FIRST 10 ROWS ONLY;
/
