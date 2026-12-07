-- Identificacao da instancia

SELECT

    VERSION() AS versao,

    @@port AS porta,

    @@datadir AS diretorio,

    @@innodb_file_per_table AS file_per_table,

    @@require_secure_transport AS tls_obrigatorio;


-- Confirmar os tres schemas

SELECT

    SCHEMA_NAME

FROM INFORMATION_SCHEMA.SCHEMATA

WHERE SCHEMA_NAME IN (

    'gestao_clinica',
    'clinica_seguranca',
    'clinica_dba'

);


-- Confirmar as tabelas existentes

SELECT

    TABLE_SCHEMA,

    COUNT(*) AS total_tabelas

FROM INFORMATION_SCHEMA.TABLES

WHERE TABLE_SCHEMA IN (

    'gestao_clinica',
    'clinica_seguranca',
    'clinica_dba'

)

AND TABLE_TYPE = 'BASE TABLE'

GROUP BY TABLE_SCHEMA;


-- Confirmar o total geral

SELECT

    COUNT(*) AS total_tabelas

FROM INFORMATION_SCHEMA.TABLES

WHERE TABLE_SCHEMA IN (

    'gestao_clinica',
    'clinica_seguranca',
    'clinica_dba'

)

AND TABLE_TYPE = 'BASE TABLE';


-- Confirmar as views administrativas

SELECT

    TABLE_SCHEMA,

    TABLE_NAME,

    SECURITY_TYPE

FROM INFORMATION_SCHEMA.VIEWS

WHERE TABLE_SCHEMA = 'clinica_dba'

AND TABLE_NAME IN (

    'vw_armazenamento_schemas',

    'vw_armazenamento_tabelas'

);


-- Confirmar a seguranca TLS

SHOW SESSION STATUS LIKE 'Ssl_cipher';

SHOW SESSION STATUS LIKE 'Ssl_version';


-- Confirmar os logs

SHOW VARIABLES LIKE 'general_log';

SHOW VARIABLES LIKE 'slow_query_log';

SHOW VARIABLES LIKE 'log_error';


-- Confirmar a auditoria

SELECT

    TRIGGER_SCHEMA,

    TRIGGER_NAME,

    DEFINER

FROM INFORMATION_SCHEMA.TRIGGERS

WHERE TRIGGER_SCHEMA IN (

    'gestao_clinica',
    'clinica_seguranca',
    'clinica_dba'

);


-- Resumo final de armazenamento

SELECT *

FROM clinica_dba.vw_armazenamento_schemas;
