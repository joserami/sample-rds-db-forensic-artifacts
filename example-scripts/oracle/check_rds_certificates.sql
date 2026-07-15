/* Oracle equivalent of MSSQL check_rds_certificates.sql — wallet/SSL config */
SELECT (SELECT VALUE FROM V$PARAMETER WHERE NAME = 'wallet_root') AS wallet_root,
    (SELECT VALUE FROM V$PARAMETER WHERE NAME = 'ssl_version') AS ssl_version, SYSDATE AS runtime
FROM DUAL;
/
