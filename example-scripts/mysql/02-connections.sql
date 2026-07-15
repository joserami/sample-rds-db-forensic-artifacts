-- Example: Show current connections
SELECT 
    id,
    user,
    host,
    db,
    command,
    time,
    state,
    info
FROM information_schema.processlist
WHERE user != 'system user'
ORDER BY time DESC;
