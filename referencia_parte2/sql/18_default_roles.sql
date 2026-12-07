
SET DEFAULT ROLE
    'role_clinica_dba'@'%'
TO 'clinica_dba01'@'127.0.0.1';

SET DEFAULT ROLE
    'role_clinica_medico'@'%'
TO 'clinica_medico01'@'127.0.0.1';

SET DEFAULT ROLE
    'role_clinica_recepcao'@'%'
TO 'clinica_recepcao01'@'127.0.0.1';

SET DEFAULT ROLE
    'role_clinica_financeiro'@'%'
TO 'clinica_financeiro01'@'127.0.0.1';


-- Verificar as roles atribuídas

SELECT
    FROM_USER AS role_nome,
    FROM_HOST AS role_host,
    TO_USER AS utilizador,
    TO_HOST AS utilizador_host
FROM mysql.role_edges
WHERE TO_USER LIKE 'clinica%';


-- Verificar as roles predefinidas

SELECT *
FROM mysql.default_roles
WHERE USER LIKE 'clinica%';
