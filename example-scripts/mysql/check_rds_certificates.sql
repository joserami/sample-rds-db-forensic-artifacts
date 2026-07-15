/* MySQL equivalent of MSSQL check_rds_certificates.sql — SSL config */
SELECT @@have_ssl AS ssl_available, @@ssl_ca AS ca_certificate, @@ssl_cert AS server_certificate,
    @@ssl_key AS server_key, @@ssl_cipher AS ssl_cipher, @@tls_version AS tls_version,
    @@require_secure_transport AS require_secure_transport, NOW() AS runtime;
