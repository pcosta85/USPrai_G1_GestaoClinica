CREATE USER IF NOT EXISTS
    'clinica_audit_definer'@'localhost'
IDENTIFIED WITH caching_sha2_password
BY RANDOM PASSWORD
ACCOUNT LOCK;

-- Apenas inserção no histórico de alterações

GRANT INSERT
ON clinica_seguranca.historico_alteracoes
TO 'clinica_audit_definer'@'localhost';

-- Identificação do utilizador responsável

GRANT SELECT (
    usuario_id,
    mysql_username
)
ON clinica_seguranca.usuarios
TO 'clinica_audit_definer'@'localhost';

-- Privilégios necessários aos triggers

GRANT TRIGGER, SELECT
ON gestao_clinica.consultas
TO 'clinica_audit_definer'@'localhost';

GRANT TRIGGER, SELECT
ON gestao_clinica.pagamentos
TO 'clinica_audit_definer'@'localhost';

GRANT TRIGGER, SELECT
ON clinica_seguranca.usuarios
TO 'clinica_audit_definer'@'localhost';

SHOW GRANTS
FOR 'clinica_audit_definer'@'localhost';
