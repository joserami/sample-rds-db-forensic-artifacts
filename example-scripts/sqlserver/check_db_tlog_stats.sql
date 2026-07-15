DECLARE @date DATE, @time TIME, @runtime DATETIME;
SET @runtime = GETDATE();
SET @date = CONVERT(DATE, @runtime);
SET @time = CONVERT(TIME, @runtime);

SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET ROWCOUNT 0;

SELECT 
    [DBNAME] = d.name, 
    ls.database_id, 
    ls.recovery_model, 
    ls.log_min_lsn, 
    ls.log_end_lsn, 
    ls.current_vlf_sequence_number, 
    ls.current_vlf_size_mb, 
    ls.total_vlf_count, 
    ls.total_log_size_mb, 
    ls.active_vlf_count, 
    ls.active_log_size_mb, 
    ls.log_truncation_holdup_reason, 
    ls.log_backup_time, 
    ls.log_backup_lsn, 
    ls.log_since_last_log_backup_mb, 
    ls.log_checkpoint_lsn, 
    ls.log_since_last_checkpoint_mb, 
    ls.log_recovery_lsn, 
    ls.log_recovery_size_mb, 
    ls.recovery_vlf_count,
    [runtime] = CONVERT(VARCHAR(23), @runtime, 121),
    [date] = CONVERT(VARCHAR(23), @date, 121),
    [time] = CONVERT(VARCHAR(23), @time, 121)
  FROM sys.databases AS d
	CROSS APPLY sys.dm_db_log_stats(d.database_id) ls   
