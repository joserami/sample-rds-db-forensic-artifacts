-- Example: List all MySQL users and their privileges
SELECT 
    User,
    Host,
    authentication_string,
    plugin,
    password_expired,
    password_last_changed,
    account_locked
FROM mysql.user
ORDER BY User, Host;
