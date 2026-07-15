/* MySQL equivalent of MSSQL get_top_most_costly_execs_mem_historic.sql */
SELECT DIGEST AS query_digest, COUNT_STAR AS execution_count, SUM_ROWS_EXAMINED AS total_rows_examined,
    ROUND(SUM_CREATED_TMP_TABLES, 0) AS total_tmp_tables,
    ROUND(SUM_CREATED_TMP_DISK_TABLES, 0) AS total_tmp_disk_tables,
    ROUND(SUM_SORT_MERGE_PASSES, 0) AS sort_merge_passes,
    LEFT(DIGEST_TEXT, 500) AS query_text, NOW() AS runtime
FROM performance_schema.events_statements_summary_by_digest
WHERE COUNT_STAR > 0 ORDER BY (SUM_CREATED_TMP_DISK_TABLES + SUM_SORT_MERGE_PASSES) DESC LIMIT 10;
