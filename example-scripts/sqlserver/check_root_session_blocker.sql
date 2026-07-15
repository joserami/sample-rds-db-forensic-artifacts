DECLARE @date DATE, @time TIME, @runtime DATETIME;
SET @runtime = GETDATE();
SET @date = CONVERT(DATE, @runtime);
SET @time = CONVERT(TIME, @runtime);

SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET ROWCOUNT 0;

SELECT 
    s.session_id, 
    r.status,
    [DBName] = db_name(r.database_id),
    r.blocking_session_id,  
    r.wait_type, 
    wait_resource,
    [SecondsBlocked] = r.wait_time / 1000.0,
    [TimeElapsedInSeconds] = r.total_elapsed_time / (1000.0),
    s.login_time,
    r.start_time,
    [statement_text] = substring(st.TEXT, (r.statement_start_offset / 2) + 1, ((CASE r.statement_end_offset WHEN - 1 THEN datalength(st.TEXT) ELSE r.statement_end_offset END - r.statement_start_offset) / 2) + 1),
    [command_text] = Coalesce(Quotename(Db_name(st.dbid)) + N'.' + Quotename(Object_schema_name(st.objectid, st.dbid)) + N'.' + Quotename(Object_name(st.objectid, st.dbid)), ''),
    [Message] = 'SPID ' + convert(varchar,r.blocking_session_id) + ' has been blocking ' + CONVERT(varchar,s.session_id) + ' for ' + CONVERT(varchar,r.wait_time/1000) + ' seconds.',
    [runtime] = CONVERT(VARCHAR(23), @runtime, 121),
    [date] = CONVERT(VARCHAR(23), @date, 121),
    [time] = CONVERT(VARCHAR(23), @time, 121)
 FROM sys.dm_exec_sessions AS s
    INNER JOIN sys.dm_exec_requests AS r ON r.session_id = s.session_id
    CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) AS st
WHERE r.session_id in (select blocking_session_id from sys.dm_exec_requests)   
  AND r.blocking_session_id = 0
