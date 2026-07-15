/* MySQL equivalent of MSSQL get_top_most_costly_execs_mem.sql */
SELECT t.PROCESSLIST_ID AS session_id, p.USER AS login, p.DB AS DBName,
    m.EVENT_NAME AS memory_event, m.CURRENT_NUMBER_OF_BYTES_USED AS current_bytes,
    ROUND(m.CURRENT_NUMBER_OF_BYTES_USED / 1024 / 1024, 2) AS current_mb,
    p.INFO AS query_text, NOW() AS runtime
FROM performance_schema.memory_summary_by_thread_by_event_name m
JOIN performance_schema.threads t ON m.THREAD_ID = t.THREAD_ID
JOIN information_schema.PROCESSLIST p ON t.PROCESSLIST_ID = p.ID
WHERE m.CURRENT_NUMBER_OF_BYTES_USED > 0 AND p.ID != CONNECTION_ID()
ORDER BY m.CURRENT_NUMBER_OF_BYTES_USED DESC LIMIT 10;
