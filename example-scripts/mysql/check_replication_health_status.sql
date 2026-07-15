/* MySQL equivalent of MSSQL check_ag_hadr_health_status.sql — replication health (run on REPLICA) */
SELECT c.CHANNEL_NAME AS channel_name, c.SOURCE_UUID AS source_uuid, c.SERVICE_STATE AS connection_status,
    a.SERVICE_STATE AS applier_status, a.LAST_PROCESSED_TRANSACTION AS last_applied_transaction,
    a.LAST_PROCESSED_TRANSACTION_ORIGINAL_COMMIT_TIMESTAMP AS last_applied_time,
    c.LAST_HEARTBEAT_TIMESTAMP AS last_heartbeat, c.LAST_ERROR_NUMBER AS last_error_number,
    c.LAST_ERROR_MESSAGE AS last_error_message,
    TIMESTAMPDIFF(SECOND, a.LAST_PROCESSED_TRANSACTION_ORIGINAL_COMMIT_TIMESTAMP, NOW()) AS replication_lag_seconds,
    NOW() AS runtime
FROM performance_schema.replication_connection_status c
LEFT JOIN performance_schema.replication_applier_status_by_coordinator a ON c.CHANNEL_NAME = a.CHANNEL_NAME;
