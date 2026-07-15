/* MySQL equivalent of MSSQL get_tempdb_usage_by_transaction.sql */
SELECT ess.THREAD_ID AS session_id, p.USER AS login_name, p.HOST AS host, p.DB AS DBName,
    p.COMMAND AS status, ess.SUM_CREATED_TMP_TABLES AS tmp_tables_created,
    ess.SUM_CREATED_TMP_DISK_TABLES AS tmp_disk_tables_created, p.INFO AS query_text, NOW() AS runtime
FROM performance_schema.events_statements_summary_by_thread_by_event_name ess
JOIN performance_schema.threads t ON ess.THREAD_ID = t.THREAD_ID
JOIN information_schema.PROCESSLIST p ON t.PROCESSLIST_ID = p.ID
WHERE ess.SUM_CREATED_TMP_TABLES > 0 AND p.ID != CONNECTION_ID()
ORDER BY ess.SUM_CREATED_TMP_DISK_TABLES DESC LIMIT 20;
