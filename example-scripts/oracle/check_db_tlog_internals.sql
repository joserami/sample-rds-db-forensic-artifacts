/* Oracle equivalent of MSSQL check_db_tlog_internals.sql — redo log internals */
SELECT l.GROUP# AS log_group, l.THREAD# AS thread_num, l.SEQUENCE# AS sequence_num,
    l.BYTES AS log_size_bytes, ROUND(l.BYTES / 1024 / 1024, 2) AS log_size_mb, l.BLOCKSIZE AS block_size,
    l.STATUS AS log_status,
    CASE l.STATUS WHEN 'UNUSED' THEN 'Never written to' WHEN 'CURRENT' THEN 'Currently active'
        WHEN 'ACTIVE' THEN 'Needed for recovery' WHEN 'INACTIVE' THEN 'No longer needed' ELSE 'Unknown' END AS status_desc,
    l.ARCHIVED AS archived, l.FIRST_CHANGE# AS first_change_scn, l.FIRST_TIME AS first_time,
    lf.MEMBER AS log_file_path, lf.STATUS AS file_status, SYSDATE AS runtime
FROM V$LOG l JOIN V$LOGFILE lf ON l.GROUP# = lf.GROUP# ORDER BY l.GROUP#, lf.MEMBER;
/
