DECLARE @date DATE, @time TIME, @runtime DATETIME;

SET @runtime = GETDATE();
SET @date = CONVERT(DATE, @runtime);
SET @time = CONVERT(TIME, @runtime); 

SET ROWCOUNT 0;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

SELECT 
    [Database_Name_DBID]     = db_name(database_id) + ' --- DB_ID: (' + CONVERT(VARCHAR(5), database_id) + ')',  
    [Encryption_State]  = encryption_state_desc + ' --- State Code: (' + CONVERT(VARCHAR(5), encryption_state) + ')', 
    [Percent_Complete]  = CASE 
                            WHEN encryption_state = 3 THEN 100
                            ELSE percent_complete
                           END,
    [Key_Algorithm]     = key_algorithm,
    [Key_Length]        = key_length,
    [Encryptor_Type]    = encryptor_type,
    [runtime] = CONVERT(VARCHAR(23), @runtime, 121),
    [date] = CONVERT(VARCHAR(23), @date, 121),
    [time] = CONVERT(VARCHAR(23), @time, 121)
FROM sys.dm_database_encryption_keys

