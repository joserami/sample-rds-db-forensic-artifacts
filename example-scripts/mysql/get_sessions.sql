/* MySQL equivalent of MSSQL get_sessions.sql */
SELECT p.ID AS SPID,
    COALESCE((SELECT w.blocking_pid FROM sys.innodb_lock_waits w
     WHERE w.waiting_pid = p.ID LIMIT 1), 0) AS BlkBy,
    CONCAT(FLOOR(p.TIME / 86400), ':', SEC_TO_TIME(p.TIME % 86400)) AS `D:HH:MM:SS`,
    p.COMMAND AS CommandType, p.STATE AS STATUS, p.USER AS `Login`, p.HOST AS Host,
    p.DB AS DBName, p.INFO AS SQLStatement, p.TIME AS TimeElapsedInSeconds, NOW() AS runtime
FROM information_schema.PROCESSLIST p WHERE p.COMMAND != 'Sleep' AND p.ID != CONNECTION_ID() ORDER BY p.ID ASC;
