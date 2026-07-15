/* PostgreSQL equivalent of MSSQL check_tde_db_status.sql — encryption status */
SELECT d.datname AS "Database_Name", current_setting('ssl') AS ssl_enabled,
    current_setting('data_checksums') AS data_checksums,
    (SELECT EXISTS(SELECT 1 FROM pg_extension WHERE extname = 'pgcrypto')) AS pgcrypto_installed,
    pg_size_pretty(pg_database_size(d.datname)) AS database_size, NOW() AS runtime
FROM pg_database d WHERE d.datistemplate = false;
