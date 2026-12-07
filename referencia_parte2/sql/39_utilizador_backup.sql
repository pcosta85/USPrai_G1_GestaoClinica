SELECT @@port, @@datadir;

CREATE USER IF NOT EXISTS
    'backup_clinica'@'localhost'

IDENTIFIED BY RANDOM PASSWORD

REQUIRE SSL;


GRANT SELECT, SHOW VIEW, TRIGGER, EVENT

ON gestao_clinica.*

TO 'backup_clinica'@'localhost';


GRANT SELECT, SHOW VIEW, TRIGGER, EVENT

ON clinica_seguranca.*

TO 'backup_clinica'@'localhost';


GRANT SELECT, SHOW VIEW, TRIGGER, EVENT

ON clinica_dba.*

TO 'backup_clinica'@'localhost';


-- Necessario para consultar definicoes de rotinas

GRANT SHOW_ROUTINE

ON *.*

TO 'backup_clinica'@'localhost';


-- Coordenadas e rotacao dos binary logs

GRANT RELOAD, REPLICATION CLIENT

ON *.*

TO 'backup_clinica'@'localhost';


SHOW GRANTS

FOR 'backup_clinica'@'localhost';
