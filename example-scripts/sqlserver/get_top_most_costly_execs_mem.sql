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

SELECT -- TOP 10 
    mg.requested_memory_kb, 
    mg.granted_memory_kb, 
    mg.used_memory_kb,
    st.text, 
    qp.query_plan,
    [runtime] = CONVERT(VARCHAR(23), @runtime, 121),
    [date] = CONVERT(VARCHAR(23), @date, 121),
    [time] = CONVERT(VARCHAR(23), @time, 121)
FROM sys.dm_exec_query_memory_grants mg
CROSS APPLY sys.dm_exec_sql_text(mg.sql_handle) AS st
CROSS APPLY sys.dm_exec_query_plan(mg.plan_handle) AS qp
ORDER BY mg.requested_memory_kb DESC;

SET ROWCOUNT 0;
