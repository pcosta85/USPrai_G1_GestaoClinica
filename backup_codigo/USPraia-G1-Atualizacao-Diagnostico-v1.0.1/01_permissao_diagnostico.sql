-- Executar como administrador da instancia MySQLClinica (porta 3307).
-- Apenas acrescenta a permissao especifica ao perfil MEDICO ativo.
SELECT @@port AS porta, CURRENT_USER() AS conta;
START TRANSACTION;
INSERT INTO clinica_seguranca.permissoes (codigo, descricao, modulo)
SELECT 'CONSULTAS_DIAGNOSTICAR', 'Atualizar diagnostico e observacoes das proprias consultas', 'CONSULTAS'
FROM clinica_seguranca.perfis p
WHERE @@port = 3307 AND p.nome = 'MEDICO' AND p.estado = 'ATIVO'
AND NOT EXISTS (SELECT 1 FROM clinica_seguranca.permissoes pe WHERE pe.codigo = 'CONSULTAS_DIAGNOSTICAR');
INSERT INTO clinica_seguranca.perfil_permissao (perfil_id, permissao_id)
SELECT p.perfil_id, pe.permissao_id
FROM clinica_seguranca.perfis p
JOIN clinica_seguranca.permissoes pe ON pe.codigo = 'CONSULTAS_DIAGNOSTICAR'
WHERE @@port = 3307 AND p.nome = 'MEDICO' AND p.estado = 'ATIVO'
AND NOT EXISTS (SELECT 1 FROM clinica_seguranca.perfil_permissao pp WHERE pp.perfil_id = p.perfil_id AND pp.permissao_id = pe.permissao_id);
COMMIT;
SELECT p.nome AS perfil, pe.codigo AS permissao FROM clinica_seguranca.perfil_permissao pp JOIN clinica_seguranca.perfis p ON p.perfil_id = pp.perfil_id JOIN clinica_seguranca.permissoes pe ON pe.permissao_id = pp.permissao_id WHERE pe.codigo = 'CONSULTAS_DIAGNOSTICAR';
