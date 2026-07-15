DECLARE @date DATE, @time TIME, @runtime DATETIME;
SET @runtime = GETDATE();
SET @date = CONVERT(DATE, @runtime);
SET @time = CONVERT(TIME, @runtime);

SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET ROWCOUNT 0;


SELECT 
    [Certificate_Name] = name, 
    [Certificate_ID] = certificate_id,
    [Key_Length] = key_length,
    [Encryption_Type] = pvt_key_encryption_type_desc,
    [Issuer] = issuer_name,
    [runtime] = CONVERT(VARCHAR(23), @runtime, 121),
    [date] = CONVERT(VARCHAR(23), @date, 121),
    [time] = CONVERT(VARCHAR(23), @time, 121)
  FROM master.sys.certificates WHERE name LIKE 'RDSTDECertificate%';

