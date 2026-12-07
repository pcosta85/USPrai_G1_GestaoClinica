-- Confirmar as roles existentes

SELECT User, Host
FROM mysql.user
WHERE User IN (

    'role_clinica_dba',
    'role_clinica_medico',
    'role_clinica_recepcao',
    'role_clinica_financeiro'

);
