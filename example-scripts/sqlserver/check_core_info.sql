DECLARE @date DATE, @time TIME, @runtime DATETIME;
SET @runtime = GETDATE();
SET @date = CONVERT(DATE, @runtime);
SET @time = CONVERT(TIME, @runtime);

SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET ROWCOUNT 0;

SELECT  
    cpu_count, 
	[hyperthread_ratio] = CAST(cpu_count / hyperthread_ratio AS VARCHAR(50)) + ':1', 
	[cores] = CASE WHEN hyperthread_ratio = cpu_count THEN cpu_count ELSE socket_count * cores_per_socket END,
	[hyperthread_cnt] = CASE WHEN hyperthread_ratio = cpu_count THEN 0 ELSE hyperthread_ratio END,
	socket_count,
	cores_per_socket,
	numa_node_count,
    [runtime] = CONVERT(VARCHAR(23), @runtime, 121),
    [date] = CONVERT(VARCHAR(23), @date, 121),
    [time] = CONVERT(VARCHAR(23), @time, 121)
FROM master.sys.dm_os_sys_info
