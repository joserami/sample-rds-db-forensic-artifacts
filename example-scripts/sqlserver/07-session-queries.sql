SELECT
    s.session_id,
    s.login_name,
    s.host_name,
    DB_NAME(s.database_id) AS database_name,
    s.status,
    s.cpu_time,
    s.memory_usage,
    s.total_elapsed_time,
    s.last_request_start_time,
    s.last_request_end_time,
    r.command,
    r.wait_type,
    r.wait_time,
    r.blocking_session_id,
    t.text AS current_query,
    SUBSTRING(t.text, (r.statement_start_offset/2)+1,
        CASE WHEN r.statement_end_offset = -1 THEN LEN(t.text)
             ELSE (r.statement_end_offset - r.statement_start_offset)/2 + 1
        END) AS current_statement,
    ib.event_info AS last_query
FROM sys.dm_exec_sessions s
LEFT JOIN sys.dm_exec_connections c ON s.session_id = c.session_id
LEFT JOIN sys.dm_exec_requests r ON s.session_id = r.session_id
OUTER APPLY sys.dm_exec_sql_text(COALESCE(r.sql_handle, c.most_recent_sql_handle)) t
OUTER APPLY sys.dm_exec_input_buffer(s.session_id, r.request_id) ib
WHERE s.is_user_process = 1
  AND s.status != 'sleeping'
ORDER BY s.cpu_time DESC;
