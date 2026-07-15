DECLARE @date DATE, @time TIME, @runtime DATETIME;
SET @runtime = GETDATE();
SET @date = CONVERT(DATE, @runtime);
SET @time = CONVERT(TIME, @runtime);

SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET ROWCOUNT 0;

SELECT 
    d.name, 
    drs.family_guid, 
    d.recovery_model_desc,
    d.state_desc, 
    d.is_auto_shrink_on,
    d.is_auto_close_on,
    [runtime] = CONVERT(VARCHAR(23), @runtime, 121),
    [date] = CONVERT(VARCHAR(23), @date, 121),
    [time] = CONVERT(VARCHAR(23), @time, 121)
FROM sys.databases d
INNER JOIN sys.database_recovery_status drs
    ON d.database_id = drs.database_id
WHERE d.name != 'master';
