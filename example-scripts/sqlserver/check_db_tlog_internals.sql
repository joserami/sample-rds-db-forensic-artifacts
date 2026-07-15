DECLARE @date DATE, @time TIME, @runtime DATETIME;
SET @runtime = GETDATE();
SET @date = CONVERT(DATE, @runtime);
SET @time = CONVERT(TIME, @runtime);

SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET ROWCOUNT 0;

SELECT 
    [DBNAME] = d.name, l.database_id, l.file_id, l.vlf_begin_offset, l.vlf_size_mb, l.vlf_sequence_number, 
	l.vlf_active, [vlf_active_desc] = case l.vlf_active when 0 then 'VLF is not in use' when 1 then 'VLF is active' else 'error' end, 
	l.vlf_status, [l.vlf_status_desc] = case l.vlf_status when 0 then 'VLF is inactive' when 1 then 'VLF is initialized but unused' when 2 then 'VLF is active' else 'error' end,
	l.vlf_parity, l.vlf_first_lsn, l.vlf_create_lsn,
    [runtime] = CONVERT(VARCHAR(23), @runtime, 121),
    [date] = CONVERT(VARCHAR(23), @date, 121),
    [time] = CONVERT(VARCHAR(23), @time, 121)
FROM sys.databases d
CROSS APPLY sys.dm_db_log_info(d.database_id) l   

