/* PostgreSQL equivalent of MSSQL get_db_file_usage.sql */
SELECT d.datname AS "DBName", pg_size_pretty(pg_database_size(d.datname)) AS "DatabaseSize",
    pg_database_size(d.datname) AS "DatabaseSizeBytes", NOW() AS runtime
FROM pg_database d WHERE d.datistemplate = false ORDER BY pg_database_size(d.datname) DESC;

SELECT COUNT(*) AS "WAL_File_Count", pg_size_pretty(SUM(size)::BIGINT) AS "Total_WAL_Size",
    pg_current_wal_lsn() AS "Current_WAL_LSN", current_setting('max_wal_size') AS "Max_WAL_Size", NOW() AS runtime
FROM pg_ls_waldir();

SELECT spcname AS "Tablespace", pg_size_pretty(pg_tablespace_size(spcname)) AS "Size",
    pg_tablespace_location(oid) AS "Location", NOW() AS runtime
FROM pg_tablespace ORDER BY pg_tablespace_size(spcname) DESC;
