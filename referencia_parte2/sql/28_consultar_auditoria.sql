-- Histórico de autenticações

SELECT *
FROM clinica_seguranca.registo_acessos
ORDER BY data_acesso DESC
LIMIT 100;


-- Autenticações inválidas

SELECT
    login_tentado,
    COUNT(*) AS total_falhas
FROM clinica_seguranca.registo_acessos
WHERE resultado = 'FALHA'
AND data_acesso >= NOW() - INTERVAL 24 HOUR
GROUP BY login_tentado
ORDER BY total_falhas DESC;


-- Atividades dos utilizadores

SELECT *
FROM clinica_seguranca.registo_atividades
ORDER BY data_atividade DESC
LIMIT 100;


-- Histórico das alterações

SELECT *
FROM clinica_seguranca.historico_alteracoes
LIMIT 100;


-- Total de alterações por tabela

SELECT
    tabela,
    operacao,
    COUNT(*) AS total
FROM clinica_seguranca.historico_alteracoes
GROUP BY tabela, operacao
ORDER BY total DESC;
