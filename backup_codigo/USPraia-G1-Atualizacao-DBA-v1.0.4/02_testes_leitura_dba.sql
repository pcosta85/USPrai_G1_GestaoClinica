-- Executar na conta DBA, porta 3307. Só leitura.
SELECT USER(),CURRENT_USER(),CURRENT_ROLE(),@@port;
CALL clinica_seguranca.sp_minhas_permissoes();
SELECT * FROM clinica_seguranca.vw_utilizadores_administracao LIMIT 10;
SELECT * FROM clinica_seguranca.vw_permissoes_perfil LIMIT 10;
SELECT * FROM clinica_seguranca.registo_acessos ORDER BY acesso_id DESC LIMIT 10;
SELECT * FROM clinica_seguranca.registo_atividades ORDER BY atividade_id DESC LIMIT 10;
SELECT usuario_id,operacao,registo_id FROM clinica_seguranca.historico_alteracoes ORDER BY historico_id DESC LIMIT 10;
SELECT * FROM clinica_dba.incidentes ORDER BY incidente_id DESC LIMIT 10;
SELECT * FROM clinica_dba.monitorizacao ORDER BY monitorizacao_id DESC LIMIT 10;
SELECT * FROM clinica_dba.registo_backups ORDER BY backup_id DESC LIMIT 10;
SELECT * FROM clinica_dba.registo_restauros ORDER BY restauro_id DESC LIMIT 10;
SELECT * FROM clinica_dba.vw_armazenamento_schemas;
SELECT * FROM clinica_dba.vw_armazenamento_tabelas ORDER BY total_mb DESC LIMIT 10;
SHOW GLOBAL STATUS LIKE 'Threads_connected';
