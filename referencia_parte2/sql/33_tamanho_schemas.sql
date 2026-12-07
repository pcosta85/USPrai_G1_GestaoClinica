-- Tamanho estimado de cada schema

SELECT

    TABLE_SCHEMA AS schema_nome,

    COUNT(*) AS total_tabelas,

    ROUND(
        SUM(DATA_LENGTH) / 1024 / 1024, 2
    ) AS dados_mb,

    ROUND(
        SUM(INDEX_LENGTH) / 1024 / 1024, 2
    ) AS indices_mb,

    ROUND(
        SUM(DATA_LENGTH + INDEX_LENGTH)
        / 1024 / 1024, 2
    ) AS total_mb

FROM INFORMATION_SCHEMA.TABLES

WHERE TABLE_SCHEMA IN (

    'gestao_clinica',
    'clinica_seguranca',
    'clinica_dba'

)

AND TABLE_TYPE = 'BASE TABLE'

GROUP BY TABLE_SCHEMA

ORDER BY total_mb DESC;


-- Tamanho total da base de dados da clinica

SELECT

    COUNT(*) AS total_tabelas,

    ROUND(
        SUM(DATA_LENGTH) / 1024 / 1024, 2
    ) AS total_dados_mb,

    ROUND(
        SUM(INDEX_LENGTH) / 1024 / 1024, 2
    ) AS total_indices_mb,

    ROUND(
        SUM(DATA_LENGTH + INDEX_LENGTH)
        / 1024 / 1024, 2
    ) AS total_geral_mb

FROM INFORMATION_SCHEMA.TABLES

WHERE TABLE_SCHEMA IN (

    'gestao_clinica',
    'clinica_seguranca',
    'clinica_dba'

)

AND TABLE_TYPE = 'BASE TABLE';
