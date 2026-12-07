
GRANT EXECUTE
ON PROCEDURE clinica_seguranca.sp_obter_autenticacao
TO
    'role_clinica_dba'@'%',
    'role_clinica_medico'@'%',
    'role_clinica_recepcao'@'%',
    'role_clinica_financeiro'@'%';

GRANT EXECUTE
ON PROCEDURE clinica_seguranca.sp_minhas_permissoes
TO
    'role_clinica_dba'@'%',
    'role_clinica_medico'@'%',
    'role_clinica_recepcao'@'%',
    'role_clinica_financeiro'@'%';

GRANT EXECUTE
ON PROCEDURE clinica_seguranca.sp_registar_acesso
TO
    'role_clinica_dba'@'%',
    'role_clinica_medico'@'%',
    'role_clinica_recepcao'@'%',
    'role_clinica_financeiro'@'%';

GRANT EXECUTE
ON PROCEDURE clinica_seguranca.sp_registar_atividade
TO
    'role_clinica_dba'@'%',
    'role_clinica_medico'@'%',
    'role_clinica_recepcao'@'%',
    'role_clinica_financeiro'@'%';
