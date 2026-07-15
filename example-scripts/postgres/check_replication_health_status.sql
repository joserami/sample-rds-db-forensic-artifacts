/* PostgreSQL equivalent of MSSQL check_ag_hadr_health_status.sql — streaming replication health (run on PRIMARY) */
SELECT r.pid AS replication_pid, r.usename AS replication_user, r.application_name AS replica_name,
    r.client_addr AS replica_address, r.state AS replication_state, r.sync_state,
    r.sent_lsn, r.write_lsn, r.flush_lsn, r.replay_lsn,
    r.write_lag, r.flush_lag, r.replay_lag,
    pg_wal_lsn_diff(r.sent_lsn, r.replay_lsn) AS replication_lag_bytes,
    pg_size_pretty(pg_wal_lsn_diff(r.sent_lsn, r.replay_lsn)) AS replication_lag_pretty,
    r.backend_start AS connection_start, NOW() AS runtime
FROM pg_stat_replication r;
