/* Oracle equivalent of MSSQL check_db_tlog_stats.sql — redo log stats */
SELECT l.GROUP# AS log_group, l.THREAD# AS thread_num, l.SEQUENCE# AS sequence_num,
    ROUND(l.BYTES / 1024 / 1024, 2) AS log_size_mb, l.MEMBERS AS member_count,
    l.STATUS AS log_status, l.ARCHIVED AS archived, l.FIRST_TIME AS first_time, l.NEXT_TIME AS next_time,
    lf.MEMBER AS log_file_path, SYSDATE AS runtime
FROM V$LOG l JOIN V$LOGFILE lf ON l.GROUP# = lf.GROUP# ORDER BY l.GROUP#;
/
