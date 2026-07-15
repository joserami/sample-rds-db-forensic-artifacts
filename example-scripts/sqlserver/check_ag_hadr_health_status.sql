DECLARE @date DATE, @time TIME, @runtime DATETIME;
SET @runtime = GETDATE();
SET @date = CONVERT(DATE, @runtime);
SET @time = CONVERT(TIME, @runtime);

SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET ROWCOUNT 0;

    SELECT 
		n.group_name,
		db_name(drs.database_id) as 'DBName',
		drs.database_state_desc,
		drs.is_local,
		drs.is_commit_participant,
		n.replica_server_name,
		n.node_name,
		rs.role_desc, 
		drs.synchronization_state_desc,
		drs.synchronization_health_desc,
		drs.is_suspended,
		drs.suspend_reason_desc,
		drs.recovery_lsn,
		drs.truncation_lsn,
		drs.last_sent_lsn,
		drs.last_sent_time,
		drs.last_received_lsn,
		drs.last_received_time,
		drs.last_hardened_lsn,
		drs.last_hardened_time,
		drs.last_redone_lsn,
		drs.last_redone_time,
		drs.log_send_queue_size,
		drs.log_send_rate,
		drs.redo_queue_size,
		drs.redo_rate,
		drs.end_of_log_lsn,
		drs.last_commit_lsn,
		drs.last_commit_time,
		drs.secondary_lag_seconds,
		[capture_time] = getdate(),
    	[runtime] = CONVERT(VARCHAR(23), @runtime, 121),
    	[date] = CONVERT(VARCHAR(23), @date, 121),
    	[time] = CONVERT(VARCHAR(23), @time, 121)
	from sys.dm_hadr_availability_replica_cluster_nodes n 
		join sys.dm_hadr_availability_replica_cluster_states cs on n.replica_server_name = cs.replica_server_name 
		join sys.dm_hadr_availability_replica_states rs on rs.replica_id = cs.replica_id 
		join sys.dm_hadr_database_replica_states drs on rs.replica_id=drs.replica_id 