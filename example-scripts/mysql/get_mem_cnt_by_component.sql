/* MySQL equivalent of MSSQL get_mem_cnt_by_component.sql */
SELECT EVENT_NAME AS Component, CURRENT_NUMBER_OF_BYTES_USED AS Memory_Bytes,
    ROUND(CURRENT_NUMBER_OF_BYTES_USED / 1024 / 1024, 2) AS `Memory_MB`, NOW() AS runtime
FROM performance_schema.memory_summary_global_by_event_name
WHERE CURRENT_NUMBER_OF_BYTES_USED > 0 ORDER BY CURRENT_NUMBER_OF_BYTES_USED DESC LIMIT 20;
