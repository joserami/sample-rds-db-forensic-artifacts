/* MySQL equivalent of MSSQL get_cpu_numa.sql — thread/connection stats */
SELECT VARIABLE_NAME AS Metric, VARIABLE_VALUE AS Value
FROM performance_schema.global_status
WHERE VARIABLE_NAME IN ('Threads_connected', 'Threads_running', 'Threads_cached', 'Threads_created',
    'Connections', 'Max_used_connections', 'Innodb_buffer_pool_read_requests', 'Innodb_buffer_pool_reads')
ORDER BY VARIABLE_NAME;
