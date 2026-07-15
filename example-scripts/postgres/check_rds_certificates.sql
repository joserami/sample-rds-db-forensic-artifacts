/* PostgreSQL equivalent of MSSQL check_rds_certificates.sql — SSL config */
SELECT current_setting('ssl') AS ssl_enabled, current_setting('ssl_cert_file') AS certificate_file,
    current_setting('ssl_key_file') AS key_file, current_setting('ssl_ca_file') AS ca_file,
    current_setting('ssl_ciphers') AS ssl_ciphers,
    current_setting('ssl_min_protocol_version') AS min_protocol_version, NOW() AS runtime;
