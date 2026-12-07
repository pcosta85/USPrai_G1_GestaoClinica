
-- Role exclusiva para demonstração

CREATE ROLE IF NOT EXISTS
    'role_clinica_teste_revoke'@'%';


-- Atribuir uma permissão

GRANT SELECT
ON gestao_clinica.especialidades
TO 'role_clinica_teste_revoke'@'%';


-- Verificar antes do REVOKE

SHOW GRANTS
FOR 'role_clinica_teste_revoke'@'%';


-- Retirar a permissão

REVOKE SELECT
ON gestao_clinica.especialidades
FROM 'role_clinica_teste_revoke'@'%';


-- Verificar depois do REVOKE

SHOW GRANTS
FOR 'role_clinica_teste_revoke'@'%';


-- Eliminar apenas a role temporária

DROP ROLE 'role_clinica_teste_revoke'@'%';
