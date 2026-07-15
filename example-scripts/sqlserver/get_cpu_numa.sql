SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

DECLARE @date DATE, @time TIME, @runtime DATETIME;
DECLARE @records INT = 10;

SET @runtime = GETDATE();
SET @date = CONVERT(DATE, @runtime);
SET @time = CONVERT(TIME, @runtime); 

SET ROWCOUNT @records;


SELECT 
    parent_node_id AS [NUMA_Node_ID], 
    SUM(current_tasks_count) AS [Total_Tasks], 
    SUM(runnable_tasks_count) AS [Queued_Tasks], 
    SUM(active_workers_count) AS [Active_Workers],
    AVG(load_factor) AS [Avg_Load_Factor],
    [runtime] = CONVERT(VARCHAR(23), @runtime, 121),
    [date] = CONVERT(VARCHAR(23), @date, 121),
    [time] = CONVERT(VARCHAR(23), @time, 121)
FROM sys.dm_os_schedulers
WHERE status = 'VISIBLE ONLINE'
GROUP BY parent_node_id;

SET ROWCOUNT 0;
