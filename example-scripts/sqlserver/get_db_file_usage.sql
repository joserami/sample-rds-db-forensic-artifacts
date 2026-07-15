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

if OBJECT_ID('tempdb..#logspace') is not null drop table #logspace;
create table #logspace
	(DBName				sysname
	,[LogSize(MB)]		decimal(20,8)
	,[LogSpaceUsed(%)]	decimal(20,8)
	,[Status]			int)

insert into #logspace (DBName, [LogSize(MB)], [LogSpaceUsed(%)], [Status])
	EXEC('DBCC SQLPERF(logspace);');


if OBJECT_ID('tempdb..#pendingIOs') is not null drop table #pendingIOs;
	SELECT
		[Pending_IOs]	= COUNT (*),
		[DBName]		= LTRIM(RTRIM(DB_NAME ([vfs].[database_id]))),
		[FileName]		= [mf].[name],
		[FileType]		= [mf].[type_desc],
		[TotalStall]	= SUM ([pior].[io_pending_ms_ticks])
	INTO #pendingIOs
	FROM sys.dm_io_pending_io_requests AS [pior]
	JOIN sys.dm_io_virtual_file_stats (NULL, NULL) AS [vfs] ON [vfs].[file_handle] = [pior].[io_handle]
	JOIN sys.master_files AS [mf] ON [mf].[database_id] = [vfs].[database_id] AND [mf].[file_id] = [vfs].[file_id]
	WHERE [pior].[io_pending] = 1
	GROUP BY [vfs].[database_id], [mf].[name], [mf].[type_desc]
	ORDER BY [vfs].[database_id], [mf].[name];


if OBJECT_ID('tempdb..#log_reuse_waits') is not null drop table #log_reuse_waits;
	SELECT name, [log_reuse_wait_desc]
	  INTO #log_reuse_waits
	  FROM sys.databases

select 
	 [CurrentTime]=@runtime
	,l.DBName
	,[Recovery]=CONVERT(varchar(20),DatabasePropertyEx(l.DBName,'Recovery'))
	,[FileName] = isnull(pios.[FileName],'')
	,[FileType] = isnull(pios.FileType,'')
	,[Pending_IOs] = isnull(pios.Pending_IOs,'')
	,[TotalStall] = isnull(pios.TotalStall,'')
	,l.[LogSize(MB)]
	,[LogSpaceUsed(MB)]=CONVERT(decimal(20,2),(l.[LogSize(MB)] * l.[LogSpaceUsed(%)])/100)
	,l.[LogSpaceUsed(%)]
	,l.[Status]
	,[log_reuse_wait_desc] = isnull(w.log_reuse_wait_desc,''),
	[runtime] = CONVERT(VARCHAR(23), @runtime, 121),
    [date] = CONVERT(VARCHAR(23), @date, 121),
    [time] = CONVERT(VARCHAR(23), @time, 121)
  from #logspace l 
	left join #pendingIOs pios on l.DBName = pios.DBName
	left join #log_reuse_waits w on w.name = l.DBName
 order by [LogSpaceUsed(%)] DESC;
SET ROWCOUNT 0;
