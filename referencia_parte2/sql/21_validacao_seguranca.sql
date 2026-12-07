
-- 1. Verificar instância

SELECT
    VERSION(),
    @@port,
    @@datadir;


-- 2. Verificar contas e roles

SELECT
    User,
    Host,
    plugin,
    account_locked
FROM mysql.user
WHERE User LIKE 'clinica%'
OR User LIKE 'role_clinica%';


-- 3. Verificar atribuição de roles

SELECT
    FROM_USER AS role_nome,
    TO_USER AS utilizador
FROM mysql.role_edges
WHERE TO_USER LIKE 'clinica%';


-- 4. Verificar roles predefinidas

SELECT *
FROM mysql.default_roles
WHERE USER LIKE 'clinica%';


-- 5. Privilégios das roles

SHOW GRANTS FOR 'role_clinica_dba'@'%';

SHOW GRANTS FOR 'role_clinica_medico'@'%';

SHOW GRANTS FOR 'role_clinica_recepcao'@'%';

SHOW GRANTS FOR 'role_clinica_financeiro'@'%';


-- 6. Privilégios efetivos das contas

SHOW GRANTS
FOR 'clinica_medico01'@'127.0.0.1'
USING 'role_clinica_medico'@'%';

SHOW GRANTS
FOR 'clinica_recepcao01'@'127.0.0.1'
USING 'role_clinica_recepcao'@'%';

SHOW GRANTS
FOR 'clinica_financeiro01'@'127.0.0.1'
USING 'role_clinica_financeiro'@'%';

SHOW GRANTS
FOR 'clinica_dba01'@'127.0.0.1'
USING 'role_clinica_dba'@'%';


-- 7. Utilizadores da aplicação

SELECT
    u.usuario_id,
    u.username,
    u.mysql_username,
    p.nome AS perfil,
    u.estado,
    u.ultimo_acesso
FROM clinica_seguranca.usuarios u
INNER JOIN clinica_seguranca.perfis p
    ON p.perfil_id = u.perfil_id;


-- 8. Registos de autenticação

SELECT
    login_tentado,
    resultado,
    motivo,
    data_acesso
FROM clinica_seguranca.registo_acessos
ORDER BY data_acesso DESC;


-- 9. Atividades da aplicação

SELECT
    usuario_id,
    modulo,
    operacao,
    resultado,
    data_atividade
FROM clinica_seguranca.registo_atividades
ORDER BY data_atividade DESC;


-- 10. Confirmar preservação das tabelas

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
