SELECT @@port AS porta;

SHOW VARIABLES LIKE 'log_error%';

SHOW VARIABLES LIKE 'general_log%';

SHOW VARIABLES LIKE 'slow_query_log%';

SHOW VARIABLES LIKE 'long_query_time';

SHOW VARIABLES LIKE 'log_output';


-- Configurar o Slow Query Log

SET GLOBAL slow_query_log = ON;

SET GLOBAL long_query_time = 2;

SET SESSION long_query_time = 2;


-- Ativar temporariamente o General Log

SET GLOBAL general_log = ON;


-- Executar uma operação fictícia de teste

SELECT COUNT(*)
FROM gestao_clinica.pacientes;


-- Desativar após recolher a evidência

SET GLOBAL general_log = OFF;
