/* Oracle equivalent of MSSQL get_mem_cnt_by_component.sql — SGA/PGA breakdown */
SELECT 'SGA' AS "Pool", POOL AS "Component", NAME AS "Name", ROUND(BYTES / 1024 / 1024, 2) AS "Memory_MB", SYSDATE AS runtime
FROM V$SGASTAT WHERE BYTES > 0 ORDER BY BYTES DESC FETCH FIRST 20 ROWS ONLY;

SELECT 'PGA' AS "Pool", NAME AS "Component", ROUND(VALUE / 1024 / 1024, 2) AS "Memory_MB", SYSDATE AS runtime
FROM V$PGASTAT WHERE VALUE > 0 ORDER BY VALUE DESC;
/
