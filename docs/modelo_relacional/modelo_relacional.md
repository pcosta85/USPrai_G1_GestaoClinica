
# Modelo Relacional

## Projeto USPraia-G1-GestaoClinica

A base de dados foi concebida para suportar
a gestão operacional e administrativa de uma clínica.

## Arquitetura

- MySQL Community Server 8.0.45
- Instância independente MySQLClinica
- Porta 3307
- Motor InnoDB
- Codificação utf8mb4

## Schemas

### gestao_clinica

Responsável pela gestão de pacientes, médicos,
especialidades, consultas, tratamentos,
faturação e pagamentos.

Total previsto: 9 tabelas.

### clinica_seguranca

Responsável pela gestão de utilizadores,
perfis, permissões e registos de auditoria.

Total previsto: 7 tabelas.

### clinica_dba

Responsável pelo registo de incidentes,
backups, restauros, monitorização,
manutenções e configurações.

Total previsto: 6 tabelas.

## Integridade

A estrutura utiliza:

- Chaves primárias;
- Chaves estrangeiras;
- Restrições UNIQUE;
- Restrições CHECK;
- Restrições NOT NULL;
- Índices;
- Transações.

## Diagrama

O modelo EER encontra-se no ficheiro:

modelo_eer.mwb

## Validação

A validação será realizada através dos
scripts SQL de testes de integridade,
consultas, views e procedimentos armazenados.
