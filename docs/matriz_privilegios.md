
# Matriz de Privilégios

## USPraia-G1-GestaoClinica

| Operação | DBA | Médico | Receção | Financeiro |
|---|---|---|---|---|
| Consultar utilizadores | Sim | Não | Não | Não |
| Consultar auditoria | Sim | Não | Não | Não |
| Registar incidentes | Sim | Não | Não | Não |
| Registar backups | Sim | Não | Não | Não |
| Consultar pacientes associados | Não | Sim | Sim | Não |
| Cadastrar pacientes | Não | Não | Sim | Não |
| Atualizar diagnósticos próprios | Não | Sim | Não | Não |
| Registar tratamentos | Não | Sim | Não | Não |
| Agendar consultas | Não | Não | Sim | Não |
| Emitir faturas | Não | Não | Não | Sim |
| Registar pagamentos | Não | Não | Não | Sim |
| Eliminar pacientes | Não | Não | Não | Não |
| DROP DATABASE | Não | Não | Não | Não |
| ALTER TABLE | Não | Não | Não | Não |

## Roles MySQL

- role_clinica_dba
- role_clinica_medico
- role_clinica_recepcao
- role_clinica_financeiro

## Administração

Os privilégios são atribuídos através de GRANT.

Os privilégios podem ser retirados através
de REVOKE.

As roles são ativadas através de
SET DEFAULT ROLE.
