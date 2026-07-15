DECLARE @date DATE, @time TIME, @runtime DATETIME;
SET @runtime = GETDATE();
SET @date = CONVERT(DATE, @runtime);
SET @time = CONVERT(TIME, @runtime);

SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET ROWCOUNT 0;


-- Memory grants in flight
SELECT
    session_id,
    requested_memory_kb / 1024.0    AS requested_mb,
    granted_memory_kb / 1024.0      AS granted_mb,
    used_memory_kb / 1024.0         AS used_mb,
    queue_id,
    wait_order,
    is_next_candidate,
    [runtime] = CONVERT(VARCHAR(23), @runtime, 121),
    [date] = CONVERT(VARCHAR(23), @date, 121),
    [time] = CONVERT(VARCHAR(23), @time, 121)
FROM sys.dm_exec_query_memory_grants
ORDER BY granted_memory_kb DESC;