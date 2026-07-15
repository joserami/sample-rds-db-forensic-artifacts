/* Oracle equivalent of MSSQL get_top_most_costly_execs_mem_historic.sql */
SELECT SQL_ID, EXECUTIONS AS "execution_count", ROUND(SHARABLE_MEM / 1024 / 1024, 2) AS "shared_mem_mb",
    SORTS AS "total_sorts", DISK_READS AS "disk_reads", BUFFER_GETS AS "buffer_gets",
    SUBSTR(SQL_TEXT, 1, 500) AS "query_text", SYSDATE AS runtime
FROM V$SQL WHERE EXECUTIONS > 0 ORDER BY (SORTS + DISK_READS) DESC FETCH FIRST 10 ROWS ONLY;
/
