
# Normalização da Base de Dados

## Projeto USPraia-G1-GestaoClinica

## Primeira Forma Normal (1FN)

Os atributos foram definidos de forma atómica,
evitando grupos repetitivos e múltiplos valores
no mesmo campo.

## Segunda Forma Normal (2FN)

Os atributos não-chave dependem da totalidade
das respetivas chaves candidatas.

As relações muitos-para-muitos são resolvidas
através das tabelas:

- medico_especialidade;
- consulta_tratamento;
- perfil_permissao.

## Terceira Forma Normal (3FN)

Foram separadas as entidades responsáveis
pelos dados de pacientes, médicos,
especialidades, tratamentos e perfis,
evitando dependências transitivas indevidas.

## Valores históricos

Os preços unitários dos tratamentos realizados
e os valores das faturas emitidas são mantidos
como valores históricos.

## Conclusão

A modelação procura reduzir redundâncias,
evitar anomalias de atualização e garantir
consistência e integridade dos dados.
