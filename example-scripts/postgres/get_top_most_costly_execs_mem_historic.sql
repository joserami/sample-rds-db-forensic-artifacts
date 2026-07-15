/* PostgreSQL equivalent of MSSQL get_top_most_costly_execs_mem_historic.sql — requires pg_stat_statements */
SELECT queryid AS "query_id", calls AS "execution_count",
    ROUND((shared_blks_read * 8.0 / 1024)::NUMERIC, 2) AS "shared_read_mb",
    ROUND((shared_blks_hit * 8.0 / 1024)::NUMERIC, 2) AS "shared_hit_mb",
    ROUND((temp_blks_read * 8.0 / 1024)::NUMERIC, 2) AS "temp_read_mb",
    ROUND((temp_blks_written * 8.0 / 1024)::NUMERIC, 2) AS "temp_written_mb",
    LEFT(query, 500) AS "query_text", NOW() AS runtime
FROM pg_stat_statements WHERE calls > 0 ORDER BY (shared_blks_read + temp_blks_read) DESC LIMIT 10;
