/* MySQL equivalent of MSSQL get_top_most_costly_execs_cpu.sql */
SELECT DIGEST AS query_digest, COUNT_STAR AS execution_count,
    ROUND(SUM_TIMER_WAIT / 1000000000, 2) AS total_cpu_ms,
    ROUND((SUM_TIMER_WAIT / COUNT_STAR) / 1000000000, 2) AS avg_cpu_ms,
    SUM_ROWS_EXAMINED AS total_rows_examined, SUM_ROWS_SENT AS total_rows_sent,
    LEFT(DIGEST_TEXT, 500) AS query_text, 'total exec time' AS cost_description, NOW() AS runtime
FROM performance_schema.events_statements_summary_by_digest
WHERE COUNT_STAR > 0 AND SCHEMA_NAME NOT IN ('mysql', 'performance_schema', 'information_schema', 'sys')
ORDER BY SUM_TIMER_WAIT DESC LIMIT 10;
