DECLARE @date DATE, @time TIME, @runtime DATETIME;
SET @runtime = GETDATE();
SET @date = CONVERT(DATE, @runtime);
SET @time = CONVERT(TIME, @runtime);

SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET ROWCOUNT 0;


-- Overall memory clerk breakdown (top consumers outside buffer pool)
SELECT TOP 20
    [clerk_type] = type,
    [clerk_name] = name,
    [allocated_mb] = SUM(pages_kb) / 1024.0,
    [virtual_committed_mb] = SUM(virtual_memory_committed_kb) / 1024.0,
    [runtime] = CONVERT(VARCHAR(23), @runtime, 121),
    [date] = CONVERT(VARCHAR(23), @date, 121),
    [time] = CONVERT(VARCHAR(23), @time, 121)
FROM sys.dm_os_memory_clerks
WHERE type <> 'CACHESTORE_BPOOL'    -- exclude buffer pool
GROUP BY type, name
ORDER BY allocated_mb DESC;
