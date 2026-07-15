/* PostgreSQL equivalent of MSSQL check_core_info.sql */
SELECT current_setting('max_connections')::INT AS max_connections,
    current_setting('max_worker_processes')::INT AS max_worker_processes,
    current_setting('max_parallel_workers')::INT AS max_parallel_workers,
    current_setting('max_parallel_workers_per_gather')::INT AS max_parallel_workers_per_gather,
    current_setting('shared_buffers') AS shared_buffers,
    current_setting('effective_cache_size') AS effective_cache_size,
    current_setting('work_mem') AS work_mem,
    current_setting('maintenance_work_mem') AS maintenance_work_mem,
    pg_postmaster_start_time() AS server_start_time, version() AS server_version, NOW() AS runtime;
