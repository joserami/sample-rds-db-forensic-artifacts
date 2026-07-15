SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

DECLARE @date DATE, @time TIME, @runtime DATETIME;
DECLARE @records INT = 10, @sec_spent INT =  20;

SET @runtime = GETDATE();
SET @date = CONVERT(DATE, @runtime);
SET @time = CONVERT(TIME, @runtime); 


SET ROWCOUNT @records;

SELECT 
    qs.sql_handle,
    qs.execution_count,
    qs.total_worker_time AS Total_CPU,
    total_CPU_inSeconds = qs.total_worker_time/1000000,									--Converted from microseconds
    average_CPU_inSeconds = (qs.total_worker_time/1000000) / qs.execution_count,		--Converted from microseconds
    qs.total_elapsed_time,
    total_elapsed_time_inSeconds = qs.total_elapsed_time/1000000,						--Converted from microseconds
    st.text,
    qp.query_plan,
	[cost_description] = 'total workertime',
	[runtime] = @runtime,
	[date] = @date,
	[time] = @time
FROM
    sys.dm_exec_query_stats AS qs
        CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) AS st
        CROSS apply sys.dm_exec_query_plan (qs.plan_handle) AS qp
WHERE (qs.total_worker_time/1000000) / qs.execution_count > @sec_spent
ORDER BY qs.total_worker_time DESC


SELECT 
    qs.sql_handle,
    qs.execution_count,
    qs.total_worker_time AS Total_CPU,
    total_CPU_inSeconds = qs.total_worker_time/1000000,									--Converted from microseconds
    average_CPU_inSeconds = (qs.total_worker_time/1000000) / qs.execution_count,		--Converted from microseconds
    qs.total_elapsed_time,
    total_elapsed_time_inSeconds = qs.total_elapsed_time/1000000,						--Converted from microseconds
    st.text,
    qp.query_plan,
	[cost_description] = 'average CPU utilization',
    [runtime] = CONVERT(VARCHAR(23), @runtime, 121),
    [date] = CONVERT(VARCHAR(23), @date, 121),
    [time] = CONVERT(VARCHAR(23), @time, 121)
FROM
    sys.dm_exec_query_stats AS qs
        CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) AS st
        CROSS apply sys.dm_exec_query_plan (qs.plan_handle) AS qp
WHERE (qs.total_worker_time/1000000) / qs.execution_count > @sec_spent
ORDER BY [average_CPU_inSeconds] DESC

SET ROWCOUNT 0;


