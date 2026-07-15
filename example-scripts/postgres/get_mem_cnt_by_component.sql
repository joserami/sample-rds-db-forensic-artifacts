/* PostgreSQL equivalent of MSSQL get_mem_cnt_by_component.sql — shared memory allocations (PG 12+) */
SELECT name AS "Component", pg_size_pretty(size) AS "Memory", size AS "Memory_Bytes",
    pg_size_pretty(allocated_size) AS "Allocated", NOW() AS runtime
FROM pg_shmem_allocations WHERE size > 0 ORDER BY size DESC LIMIT 20;
