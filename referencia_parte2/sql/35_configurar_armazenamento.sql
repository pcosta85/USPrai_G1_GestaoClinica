USE clinica_dba;

-- Resumo de armazenamento por schema

CREATE OR REPLACE
SQL SECURITY INVOKER
VIEW vw_armazenamento_schemas AS

SELECT

    TABLE_SCHEMA AS schema_nome,

    COUNT(*) AS total_tabelas,

    ROUND(
        SUM(DATA_LENGTH) / 1048576, 2
    ) AS dados_mb,

    ROUND(
        SUM(INDEX_LENGTH) / 1048576, 2
    ) AS indices_mb,

    ROUND(
        SUM(DATA_LENGTH + INDEX_LENGTH)
        / 1048576, 2
    ) AS total_mb

FROM INFORMATION_SCHEMA.TABLES

WHERE TABLE_SCHEMA IN (

    'gestao_clinica',
    'clinica_seguranca',
    'clinica_dba'

)

AND TABLE_TYPE = 'BASE TABLE'

GROUP BY TABLE_SCHEMA;


-- Resumo individual das tabelas

CREATE OR REPLACE
SQL SECURITY INVOKER
VIEW vw_armazenamento_tabelas AS

SELECT

    TABLE_SCHEMA AS schema_nome,

    TABLE_NAME AS tabela,

    ENGINE AS motor,

    TABLE_ROWS AS registos_estimados,

    ROUND(
        DATA_LENGTH / 1048576, 2
    ) AS dados_mb,

    ROUND(
        INDEX_LENGTH / 1048576, 2
    ) AS indices_mb,

    ROUND(
        (DATA_LENGTH + INDEX_LENGTH)
        / 1048576, 2
    ) AS total_mb

FROM INFORMATION_SCHEMA.TABLES

WHERE TABLE_SCHEMA IN (

    'gestao_clinica',
    'clinica_seguranca',
    'clinica_dba'

)

AND TABLE_TYPE = 'BASE TABLE';
