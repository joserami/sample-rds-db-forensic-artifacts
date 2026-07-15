/* PostgreSQL equivalent of MSSQL get_top_most_costly_execs_cpu.sql — requires pg_stat_statements extension */
SELECT queryid AS "query_id", calls AS "execution_count",
    ROUND(total_exec_time::NUMERIC, 2) AS "total_cpu_ms",
    ROUND((total_exec_time / calls)::NUMERIC, 2) AS "avg_cpu_ms",
    rows AS "total_rows", LEFT(query, 500) AS "query_text",
    'total exec time' AS "cost_description", NOW() AS runtime
FROM pg_stat_statements WHERE calls > 0 ORDER BY total_exec_time DESC LIMIT 10;
