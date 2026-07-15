SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

DECLARE @date DATE, @time TIME, @runtime DATETIME;
DECLARE @records INT = 10, @target_mem DECIMAL(5,2) = 0.8;

SET @runtime = GETDATE();
SET @date = CONVERT(DATE, @runtime);
SET @time = CONVERT(TIME, @runtime); 


-- Memory Breakdown by Component
SELECT TOP 10
    type, 
    SUM(pages_kb) / 1024 AS [Memory MB],
    [runtime] = CONVERT(VARCHAR(23), @runtime, 121),
    [date] = CONVERT(VARCHAR(23), @date, 121),
    [time] = CONVERT(VARCHAR(23), @time, 121)
FROM sys.dm_os_memory_clerks
GROUP BY type
ORDER BY [Memory MB] DESC;

SET ROWCOUNT 0;