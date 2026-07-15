-- Example: List SQL Server logins
SELECT 
    name,
    type_desc,
    is_disabled,
    create_date,
    modify_date,
    default_database_name
FROM sys.server_principals
WHERE type IN ('S', 'U', 'G')
ORDER BY name;
