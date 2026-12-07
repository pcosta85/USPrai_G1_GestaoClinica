-- Tamanho individual das tabelas

SELECT

    TABLE_SCHEMA AS schema_nome,

    TABLE_NAME AS tabela,

    ENGINE AS motor,

    TABLE_ROWS AS registos_estimados,

    ROUND(
        DATA_LENGTH / 1024 / 1024, 2
    ) AS dados_mb,

    ROUND(
        INDEX_LENGTH / 1024 / 1024, 2
    ) AS indices_mb,

    ROUND(
        (DATA_LENGTH + INDEX_LENGTH)
        / 1024 / 1024, 2
    ) AS total_mb,

    ROUND(
        DATA_FREE / 1024 / 1024, 2
    ) AS espaco_livre_interno_mb

FROM INFORMATION_SCHEMA.TABLES

WHERE TABLE_SCHEMA IN (

    'gestao_clinica',
    'clinica_seguranca',
    'clinica_dba'

)

AND TABLE_TYPE = 'BASE TABLE'

ORDER BY total_mb DESC;


-- Dez tabelas com maior tamanho estimado

SELECT

    TABLE_SCHEMA,
    TABLE_NAME,

    ROUND(
        (DATA_LENGTH + INDEX_LENGTH)
        / 1024 / 1024, 2
    ) AS tamanho_mb

FROM INFORMATION_SCHEMA.TABLES

WHERE TABLE_SCHEMA IN (

    'gestao_clinica',
    'clinica_seguranca',
    'clinica_dba'

)

AND TABLE_TYPE = 'BASE TABLE'

ORDER BY tamanho_mb DESC

LIMIT 10;


-- Distribuicao dos indices

SELECT

    TABLE_SCHEMA,
    TABLE_NAME,
    INDEX_NAME,
    INDEX_TYPE,
    NON_UNIQUE,

    GROUP_CONCAT(
        COLUMN_NAME
        ORDER BY SEQ_IN_INDEX
        SEPARATOR ', '
    ) AS colunas

FROM INFORMATION_SCHEMA.STATISTICS

WHERE TABLE_SCHEMA IN (

    'gestao_clinica',
    'clinica_seguranca',
    'clinica_dba'

)

GROUP BY

    TABLE_SCHEMA,
    TABLE_NAME,
    INDEX_NAME,
    INDEX_TYPE,
    NON_UNIQUE

ORDER BY TABLE_SCHEMA, TABLE_NAME, INDEX_NAME;
