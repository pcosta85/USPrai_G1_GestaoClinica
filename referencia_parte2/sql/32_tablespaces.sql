-- Verificar tablespaces individuais

SHOW VARIABLES LIKE 'innodb_file_per_table';

-- Inventario dos tablespaces InnoDB

SELECT
    SPACE,
    NAME,
    SPACE_TYPE,
    ROW_FORMAT,
    PAGE_SIZE,

    ROUND(
        FILE_SIZE / 1024 / 1024, 2
    ) AS tamanho_ficheiro_mb,

    ROUND(
        ALLOCATED_SIZE / 1024 / 1024, 2
    ) AS espaco_alocado_mb

FROM INFORMATION_SCHEMA.INNODB_TABLESPACES

ORDER BY NAME;

-- Tablespaces dos schemas da clinica

SELECT
    SPACE,
    NAME,
    SPACE_TYPE,

    ROUND(
        FILE_SIZE / 1024 / 1024, 2
    ) AS tamanho_mb

FROM INFORMATION_SCHEMA.INNODB_TABLESPACES

WHERE NAME LIKE 'gestao_clinica/%'

   OR NAME LIKE 'clinica_seguranca/%'

   OR NAME LIKE 'clinica_dba/%'

ORDER BY NAME;

-- Caminho dos ficheiros fisicos

SELECT
    t.NAME AS tablespace,
    d.PATH AS caminho_ficheiro,

    ROUND(
        t.FILE_SIZE / 1024 / 1024, 2
    ) AS tamanho_mb

FROM INFORMATION_SCHEMA.INNODB_TABLESPACES t

INNER JOIN INFORMATION_SCHEMA.INNODB_DATAFILES d
    ON d.SPACE = t.SPACE

WHERE t.NAME LIKE 'gestao_clinica/%'

   OR t.NAME LIKE 'clinica_seguranca/%'

   OR t.NAME LIKE 'clinica_dba/%'

ORDER BY t.NAME;
