/* Oracle equivalent of MSSQL get_top_most_costly_execs_cpu.sql */
SELECT SQL_ID, EXECUTIONS AS "execution_count", ROUND(CPU_TIME / 1000000, 2) AS "total_cpu_seconds",
    ROUND((CPU_TIME / NULLIF(EXECUTIONS, 0)) / 1000000, 2) AS "avg_cpu_seconds",
    ROUND(ELAPSED_TIME / 1000000, 2) AS "total_elapsed_seconds", ROWS_PROCESSED AS "total_rows",
    SUBSTR(SQL_TEXT, 1, 500) AS "query_text", 'total CPU time' AS "cost_description", SYSDATE AS runtime
FROM V$SQL WHERE EXECUTIONS > 0 AND CPU_TIME > 0 ORDER BY CPU_TIME DESC FETCH FIRST 10 ROWS ONLY;
/
