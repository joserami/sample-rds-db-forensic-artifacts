/* MySQL equivalent of MSSQL get_db_file_usage.sql */
SELECT table_schema AS DBName, ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) AS `DataSize_MB`,
    ROUND(SUM(data_free) / 1024 / 1024, 2) AS `FreeSpace_MB`, COUNT(*) AS `Table_Count`, NOW() AS runtime
FROM information_schema.TABLES
WHERE table_schema NOT IN ('mysql', 'information_schema', 'performance_schema', 'sys')
GROUP BY table_schema ORDER BY SUM(data_length + index_length) DESC;

SELECT VARIABLE_NAME AS Metric, VARIABLE_VALUE AS Value FROM performance_schema.global_status
WHERE VARIABLE_NAME IN ('Innodb_data_read', 'Innodb_data_written', 'Innodb_data_pending_reads',
    'Innodb_data_pending_writes', 'Innodb_os_log_written', 'Innodb_log_waits', 'Innodb_log_writes');
