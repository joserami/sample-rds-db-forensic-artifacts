/* Oracle equivalent of MSSQL check_ag_hadr_health_status.sql — Data Guard health */
SELECT db.NAME AS database_name, db.DB_UNIQUE_NAME AS db_unique_name, db.DATABASE_ROLE AS database_role,
    db.PROTECTION_MODE AS protection_mode, db.PROTECTION_LEVEL AS protection_level,
    db.SWITCHOVER_STATUS AS switchover_status, db.DATAGUARD_BROKER AS broker_enabled,
    ads.DEST_ID AS destination_id, ads.STATUS AS dest_status, ads.DATABASE_MODE AS standby_mode,
    ads.RECOVERY_MODE AS recovery_mode, ads.SYNCHRONIZED AS synchronized, ads.GAP_STATUS AS gap_status,
    ads.APPLIED_SEQ# AS applied_sequence, ads.ERROR AS error_message, SYSDATE AS runtime
FROM V$DATABASE db CROSS JOIN V$ARCHIVE_DEST_STATUS ads
WHERE ads.STATUS != 'INACTIVE' AND ads.DEST_ID <= 10;
/
