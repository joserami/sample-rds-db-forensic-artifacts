/* MySQL equivalent of MSSQL check_core_info.sql */
SELECT @@max_connections AS max_connections, @@innodb_buffer_pool_size AS innodb_buffer_pool_size_bytes,
    ROUND(@@innodb_buffer_pool_size / 1024 / 1024, 2) AS innodb_buffer_pool_size_mb,
    @@innodb_buffer_pool_instances AS buffer_pool_instances, @@thread_cache_size AS thread_cache_size,
    @@innodb_read_io_threads AS read_io_threads, @@innodb_write_io_threads AS write_io_threads,
    @@version AS server_version, @@version_comment AS server_version_comment, NOW() AS runtime;
