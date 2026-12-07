SELECT @@port, @@datadir;
SELECT TABLE_SCHEMA,TABLE_TYPE,COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA IN ('gestao_clinica','clinica_seguranca','clinica_dba') GROUP BY TABLE_SCHEMA,TABLE_TYPE;
SHOW SESSION STATUS LIKE 'Ssl_cipher';
