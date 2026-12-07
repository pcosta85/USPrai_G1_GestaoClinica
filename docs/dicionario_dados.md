
# Dicionário de Dados

## Projeto USPraia-G1-GestaoClinica

O dicionário de dados descreve os atributos,
tipos de dados, chaves, restrições e valores
predefinidos das tabelas do projeto.

## Schemas

- gestao_clinica
- clinica_seguranca
- clinica_dba

## Convenções

- PK: chave primária.
- FK: chave estrangeira.
- UK: chave única.
- NN: preenchimento obrigatório.
- AI: incremento automático.

## Tipos de dados

- INT UNSIGNED: identificadores.
- BIGINT UNSIGNED: registos de grande volume.
- VARCHAR: dados textuais.
- TEXT: descrições extensas.
- DATE: datas.
- DATETIME: datas e horas.
- DECIMAL: valores monetários e percentagens.
- ENUM: categorias controladas.
- JSON: dados estruturados de auditoria.

## Dicionário completo

O ficheiro dicionario_dados.csv contém os
metadados exportados diretamente do MySQL
através de INFORMATION_SCHEMA.COLUMNS.

## Proteção de dados

Não devem ser armazenadas palavras-passe
em texto simples.

Os registos de auditoria não devem incluir
palavras-passe, hashes de autenticação ou
informação clínica desnecessária.
