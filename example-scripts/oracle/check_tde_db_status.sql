/* Oracle equivalent of MSSQL check_tde_db_status.sql */
SELECT ts.TABLESPACE_NAME AS "Database_Name",
    CASE WHEN et.TS# IS NOT NULL THEN 'Encrypted' ELSE 'Not Encrypted' END AS "Encryption_State",
    et.ENCRYPTIONALG AS "Key_Algorithm", et.KEY_VERSION AS "Key_Version",
    ts.STATUS AS tablespace_status, SYSDATE AS runtime
FROM DBA_TABLESPACES ts
LEFT JOIN V$ENCRYPTED_TABLESPACES et ON ts.TABLESPACE_NAME = (SELECT df.TABLESPACE_NAME FROM DBA_DATA_FILES df WHERE df.FILE_ID = et.TS# AND ROWNUM = 1);
/
