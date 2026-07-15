DECLARE @date DATE, @time TIME, @runtime DATETIME;
SET @runtime = GETDATE();
SET @date = CONVERT(DATE, @runtime);
SET @time = CONVERT(TIME, @runtime);

SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET ROWCOUNT 0;

SELECT
     SPID                = er.session_id
    ,BlkBy               = er.blocking_session_id
    ,[D:HH:MM:SS] = CONVERT(varchar, datediff(ss, er.start_time, getdate()) / 86400) + ':' +
                    CONVERT(varchar, DATEADD(ss, datediff(ss, er.start_time, getdate()), 0), 108)
    ,er.open_transaction_count AS Transactions
    ,CPU                 = er.cpu_time
    ,IOReads             = er.logical_reads + er.reads
    ,IOWrites            = er.writes
    ,Executions = (
        SELECT MAX(cp.usecounts)
        FROM sys.dm_exec_cached_plans cp
        WHERE cp.plan_handle = er.plan_handle
     )
    ,CommandType         = er.command
    ,ObjectName = (
        SELECT TOP 1
            OBJECT_SCHEMA_NAME(qt2.objectid, qt2.dbid) + '.' + OBJECT_NAME(qt2.objectid, qt2.dbid)
        FROM sys.dm_exec_sql_text(er.sql_handle) qt2
     )
    ,SQLStatement = (
        SELECT TOP 1
            CASE
                WHEN qt3.text IS NULL THEN NULL
                WHEN er.statement_start_offset < 0 THEN qt3.text
                WHEN er.statement_start_offset = 0 AND er.statement_end_offset = -1 THEN qt3.text
                ELSE SUBSTRING(
                    qt3.text,
                    (er.statement_start_offset / 2) + 1,
                    CASE
                        WHEN er.statement_end_offset = -1 THEN DATALENGTH(qt3.text)
                        WHEN er.statement_end_offset < er.statement_start_offset THEN DATALENGTH(qt3.text)
                        ELSE (er.statement_end_offset - er.statement_start_offset) / 2 + 1
                    END)
            END
        FROM sys.dm_exec_sql_text(er.sql_handle) qt3
     )
    ,[QueryPlan] = (
        SELECT TOP 1
            CASE
                WHEN ep2.query_plan IS NULL THEN NULL
                WHEN DATALENGTH(ep2.query_plan) > 2000000 THEN '-- Plan too large (' + CAST(DATALENGTH(ep2.query_plan)/1024 AS VARCHAR) + ' KB) --'
                ELSE CONVERT(VARCHAR(MAX), ep2.query_plan)
            END
        FROM sys.dm_exec_query_plan(er.plan_handle) ep2
     )
    ,STATUS              = ses.STATUS
    ,[Login]             = ses.login_name
    ,Host                = ses.host_name
    ,[ProgramName]       = ses.program_name
    ,DBName              = DB_Name(er.database_id)
    ,LastWaitType        = er.last_wait_type
    ,StartTime           = er.start_time
    ,Protocol            = con.net_transport
    ,transaction_isolation =
        CASE ses.transaction_isolation_level
            WHEN 0 THEN 'Unspecified'
            WHEN 1 THEN 'Read Uncommitted'
            WHEN 2 THEN 'Read Committed'
            WHEN 3 THEN 'Repeatable'
            WHEN 4 THEN 'Serializable'
            WHEN 5 THEN 'Snapshot'
        END
    ,ConnectionWrites    = con.num_writes
    ,ConnectionReads     = con.num_reads
    ,ClientAddress       = con.client_net_address
    ,Authentication      = con.auth_scheme
    ,CONVERT(DECIMAL(12,2), er.PERCENT_COMPLETE) AS [PERCENT COMPLETE]
    ,CONVERT(VARCHAR(20), DATEADD(MS, er.ESTIMATED_COMPLETION_TIME, GETDATE()), 20) AS [ETA COMPLETION TIME]
    ,CONVERT(DECIMAL(12,2), er.ESTIMATED_COMPLETION_TIME / 60000.0) AS [ETA MIN]
    ,CONVERT(DECIMAL(12,2), er.ESTIMATED_COMPLETION_TIME / 3600000.0) AS [ETA HOURS],
    [runtime] = CONVERT(VARCHAR(23), @runtime, 121),
    [date] = CONVERT(VARCHAR(23), @date, 121),
    [time] = CONVERT(VARCHAR(23), @time, 121)
FROM sys.dm_exec_requests er
    LEFT JOIN sys.dm_exec_sessions ses ON ses.session_id = er.session_id
    LEFT JOIN sys.dm_exec_connections con ON con.session_id = ses.session_id
WHERE er.session_id > 50
ORDER BY
    er.blocking_session_id ASC,
    er.session_id ASC

