SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

DECLARE @date DATE, @time TIME, @runtime DATETIME;
DECLARE @records INT = 10, @target_mem DECIMAL(5,2) = 0.8;

SET @runtime = GETDATE();
SET @date = CONVERT(DATE, @runtime);
SET @time = CONVERT(TIME, @runtime); 

SET ROWCOUNT @records;


SELECT 
    [Metric] = RTRIM(ple.[object_name]) + ' - ' + RTRIM(ple.[counter_name]), 
    [numa node] = RTRIM(ple.[instance_name]), 
    [PLE_Seconds] = ple.[cntr_value],
        -- Target PLE = (Max Server Memory in GB / 4) * 300,
    [Target_PLE] = (((CONVERT(BIGINT, c.value_in_use) * @target_mem)  / 1024) * 300),
    [PLE_Action] = CASE 
                        WHEN ple.[cntr_value] < (((CONVERT(BIGINT, c.value_in_use) * @target_mem)   / 1024) * 300) THEN 'Increase Max Server Memory'
                        ELSE 'No Action Required'
                    END,
    [Physical Memory Used MB] = pm.physical_memory_in_use_kb / 1024,
    [Large Pages MB] = large_page_allocations_kb / 1024,
    [Locked Pages MB] = locked_page_allocations_kb / 1024,
    [Memory Utilization %] = pm.memory_utilization_percentage,
    [Is Memory Low?] = pm.process_physical_memory_low,
    mem_alloc.[Target_Memory MB],
    mem_alloc.[Total_Memory MB],
    [runtime] = CONVERT(VARCHAR(23), @runtime, 121),
    [date] = CONVERT(VARCHAR(23), @date, 121),
    [time] = CONVERT(VARCHAR(23), @time, 121)
FROM sys.dm_os_performance_counters ple, sys.dm_os_process_memory pm 
    INNER JOIN sys.configurations c ON c.name = 'max server memory (MB)'
    INNER JOIN (SELECT 
                    [object_name] = tar.[object_name],
                    [Target_Memory MB] = tar.[cntr_value] / 1024,
                    [Total_Memory MB] = tot.[cntr_value] / 1024
                FROM sys.dm_os_performance_counters tot
                    INNER JOIN sys.dm_os_performance_counters tar ON tar.[counter_name] = 'Target Server Memory (KB)'
                WHERE tot.[counter_name] = 'Total Server Memory (KB)') AS mem_alloc ON mem_alloc.[object_name] = 'SQLServer:Memory Manager'
WHERE ple.[object_name] LIKE '%Buffer Node%'
  AND ple.[counter_name] = 'Page life expectancy';

SET ROWCOUNT 0;
