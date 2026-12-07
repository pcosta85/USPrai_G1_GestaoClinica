-- ============================================
-- PROJETO: USPraia-G1-GestaoClinica
-- PARTE VI - INVENTARIO DE FICHEIROS
-- ============================================

SELECT
    VERSION() AS versao,
    @@hostname AS servidor,
    @@port AS porta,
    @@basedir AS diretorio_instalacao,
    @@datadir AS diretorio_dados;

-- Configuracoes de armazenamento

SHOW VARIABLES WHERE Variable_name IN (

    'datadir',
    'basedir',
    'tmpdir',

    'innodb_data_home_dir',
    'innodb_data_file_path',
    'innodb_file_per_table',

    'innodb_redo_log_capacity',
    'innodb_undo_directory',

    'innodb_temp_data_file_path',
    'innodb_page_size',
    'innodb_buffer_pool_size',

    'secure_file_priv',

    'log_error',
    'general_log_file',
    'slow_query_log_file',

    'log_bin',
    'log_bin_basename',
    'binlog_expire_logs_seconds'

);

-- Identificar os motores utilizados

SELECT
    TABLE_SCHEMA,
    ENGINE,
    COUNT(*) AS total_tabelas

FROM INFORMATION_SCHEMA.TABLES

WHERE TABLE_SCHEMA IN (
    'gestao_clinica',
    'clinica_seguranca',
    'clinica_dba'
)

AND TABLE_TYPE = 'BASE TABLE'

GROUP BY TABLE_SCHEMA, ENGINE

ORDER BY TABLE_SCHEMA;

-- Inventario das tabelas

SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    ENGINE,
    ROW_FORMAT,
    CREATE_TIME,
    UPDATE_TIME

FROM INFORMATION_SCHEMA.TABLES

WHERE TABLE_SCHEMA IN (
    'gestao_clinica',
    'clinica_seguranca',
    'clinica_dba'
)

AND TABLE_TYPE = 'BASE TABLE'

ORDER BY TABLE_SCHEMA, TABLE_NAME;
