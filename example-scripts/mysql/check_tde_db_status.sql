/* MySQL equivalent of MSSQL check_tde_db_status.sql */
SELECT t.TABLE_SCHEMA AS Database_Name, t.TABLE_NAME AS Table_Name, t.CREATE_OPTIONS AS Create_Options,
    CASE WHEN t.CREATE_OPTIONS LIKE '%ENCRYPTION%Y%' THEN 'Encrypted' ELSE 'Not Encrypted' END AS Encryption_State,
    @@have_ssl AS ssl_available, NOW() AS runtime
FROM information_schema.TABLES t
WHERE t.TABLE_SCHEMA NOT IN ('mysql', 'information_schema', 'performance_schema', 'sys')
AND t.TABLE_TYPE = 'BASE TABLE';
