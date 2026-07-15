/* Oracle equivalent of MSSQL check_core_info.sql */
SELECT (SELECT VALUE FROM V$OSSTAT WHERE STAT_NAME = 'NUM_CPUS') AS cpu_count,
    (SELECT VALUE FROM V$OSSTAT WHERE STAT_NAME = 'NUM_CPU_CORES') AS cpu_cores,
    (SELECT VALUE FROM V$OSSTAT WHERE STAT_NAME = 'NUM_CPU_SOCKETS') AS cpu_sockets,
    ROUND((SELECT VALUE FROM V$OSSTAT WHERE STAT_NAME = 'PHYSICAL_MEMORY_BYTES') / 1024 / 1024 / 1024, 2) AS physical_memory_gb,
    (SELECT VALUE FROM V$PARAMETER WHERE NAME = 'cpu_count') AS oracle_cpu_count,
    (SELECT VALUE FROM V$PARAMETER WHERE NAME = 'sga_target') AS sga_target,
    (SELECT VALUE FROM V$PARAMETER WHERE NAME = 'pga_aggregate_target') AS pga_aggregate_target,
    (SELECT VALUE FROM V$PARAMETER WHERE NAME = 'processes') AS max_processes,
    (SELECT BANNER FROM V$VERSION WHERE ROWNUM = 1) AS server_version, SYSDATE AS runtime
FROM DUAL;
/
