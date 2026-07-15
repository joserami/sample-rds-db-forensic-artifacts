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

SELECT --TOP 10 
    [query_text] = SUBSTRING(st.text, (qs.statement_start_offset/2) + 1, 
        ((CASE statement_end_offset WHEN -1 THEN DATALENGTH(st.text) ELSE qs.statement_end_offset END 
        - qs.statement_start_offset)/2) + 1), 
    [total_grant_mb]    = qs.total_grant_kb / 1024,
    [max_grant_mb]      = qs.max_grant_kb / 1024,
    [execution_count]   = qs.execution_count,
    [runtime] = CONVERT(VARCHAR(23), @runtime, 121),
    [date] = CONVERT(VARCHAR(23), @date, 121),
    [time] = CONVERT(VARCHAR(23), @time, 121)
FROM sys.dm_exec_query_stats AS qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) AS st
ORDER BY qs.total_grant_kb DESC;

SET ROWCOUNT 0;