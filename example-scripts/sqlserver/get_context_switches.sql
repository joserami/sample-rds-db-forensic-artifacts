DECLARE @SampleIntervalSeconds INT = 5; -- Time between snapshots
DECLARE @date DATE, @time TIME, @runtime DATETIME;

SET @runtime = GETDATE();
SET @date = CONVERT(DATE, @runtime);
SET @time = CONVERT(TIME, @runtime); 


-- 1. Check if the temp table exists and drop it
IF OBJECT_ID('tempdb..#context_switches_start') IS NOT NULL
    DROP TABLE #context_switches_start ;

IF OBJECT_ID('tempdb..#context_switches_final') IS NOT NULL
    DROP TABLE #context_switches_final ;

-- Capture current total context switches at the start
SELECT parent_node_id, scheduler_id, status, context_switches_count, yield_count, preemptive_switches_count
    INTO #context_switches_start 
FROM sys.dm_os_schedulers 
WHERE status = 'VISIBLE ONLINE';

-- Wait for the specified interval
WAITFOR DELAY '00:00:05'; -- Must match @SampleIntervalSeconds

-- Capture current total context switches at the end
SELECT parent_node_id, scheduler_id, status, context_switches_count, yield_count, preemptive_switches_count
    INTO #context_switches_final
FROM sys.dm_os_schedulers 
WHERE status = 'VISIBLE ONLINE';

-- Calculate and display results
SELECT 
    [parent_node_id] = f.parent_node_id, 
    [scheduler_id] = f.scheduler_id, 
    [status] = f.status,
    [context_switches_count] = f.context_switches_count - s.context_switches_count,
    [yield_count] = f.yield_count - s.yield_count,
    [preemptive_switches_count] = f.preemptive_switches_count - s.preemptive_switches_count,
    [interval_sec] = @SampleIntervalSeconds,
    [Context Switches Per Second] = (f.context_switches_count - s.context_switches_count) / @SampleIntervalSeconds,
    [runtime] = CONVERT(VARCHAR(23), @runtime, 121),
    [date] = CONVERT(VARCHAR(23), @date, 121),
    [time] = CONVERT(VARCHAR(23), @time, 121)
  FROM #context_switches_final f
 INNER JOIN #context_switches_start s ON s.parent_node_id = f.parent_node_id and s.scheduler_id = f.scheduler_id


SET ROWCOUNT 0;

