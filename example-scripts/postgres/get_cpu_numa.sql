/* PostgreSQL equivalent of MSSQL get_cpu_numa.sql — worker distribution */
SELECT sa.backend_type AS "Worker_Type", COUNT(*) AS "Total_Tasks",
    SUM(CASE WHEN sa.state = 'active' THEN 1 ELSE 0 END) AS "Active_Workers",
    SUM(CASE WHEN sa.wait_event IS NOT NULL THEN 1 ELSE 0 END) AS "Waiting_Workers", NOW() AS runtime
FROM pg_stat_activity sa GROUP BY sa.backend_type ORDER BY "Total_Tasks" DESC;
