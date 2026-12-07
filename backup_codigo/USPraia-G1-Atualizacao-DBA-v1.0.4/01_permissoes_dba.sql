-- ROOT apenas na instância MySQLClinica:3307. Não executa DML.
SELECT @@port AS porta, CURRENT_USER() AS administrador;
GRANT SELECT ON clinica_seguranca.vw_utilizadores_administracao TO 'role_clinica_dba'@'localhost';
GRANT SELECT ON clinica_seguranca.vw_permissoes_perfil TO 'role_clinica_dba'@'localhost';
GRANT SELECT ON clinica_seguranca.registo_acessos TO 'role_clinica_dba'@'localhost';
GRANT SELECT ON clinica_seguranca.registo_atividades TO 'role_clinica_dba'@'localhost';
GRANT SELECT (historico_id,usuario_id,operacao,registo_id) ON clinica_seguranca.historico_alteracoes TO 'role_clinica_dba'@'localhost';
GRANT SELECT ON clinica_dba.incidentes TO 'role_clinica_dba'@'localhost';
GRANT INSERT (usuario_id,titulo,descricao,prioridade), UPDATE (estado,solucao,data_resolucao) ON clinica_dba.incidentes TO 'role_clinica_dba'@'localhost';
GRANT SELECT ON clinica_dba.monitorizacao TO 'role_clinica_dba'@'localhost';
GRANT INSERT (usuario_id,cpu_percentagem,memoria_percentagem,disco_percentagem,conexoes_ativas,estado_servico) ON clinica_dba.monitorizacao TO 'role_clinica_dba'@'localhost';
GRANT SELECT ON clinica_dba.registo_backups TO 'role_clinica_dba'@'localhost';
GRANT INSERT (usuario_id,nome_backup,tipo_backup,caminho_ficheiro,tamanho_bytes,checksum_sha256,estado) ON clinica_dba.registo_backups TO 'role_clinica_dba'@'localhost';
GRANT SELECT ON clinica_dba.registo_restauros TO 'role_clinica_dba'@'localhost';
GRANT INSERT (backup_id,usuario_id,destino,estado,observacoes) ON clinica_dba.registo_restauros TO 'role_clinica_dba'@'localhost';
GRANT SELECT ON clinica_dba.vw_armazenamento_schemas TO 'role_clinica_dba'@'localhost';
GRANT SELECT ON clinica_dba.vw_armazenamento_tabelas TO 'role_clinica_dba'@'localhost';
SHOW GRANTS FOR 'role_clinica_dba'@'localhost';
