-- Example: List Oracle users
SELECT 
    username,
    account_status,
    lock_date,
    expiry_date,
    created,
    profile,
    default_tablespace
FROM dba_users
ORDER BY username;
