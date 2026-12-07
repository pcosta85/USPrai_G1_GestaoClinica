
# Testes de Segurança

## Projeto USPraia-G1-GestaoClinica

## Ambiente

- MySQL 8.0.45
- MySQLClinica
- Porta 3307
- Windows
- MySQL Workbench
- Python e CustomTkinter

## Resultados

| Teste | Resultado esperado | Estado |
|---|---|---|
| Ligação MySQL | Porta 3307 | Pendente |
| Autenticação válida | Acesso autorizado | Pendente |
| Autenticação inválida | Acesso negado | Pendente |
| Conta bloqueada | Acesso negado | Pendente |
| Role DBA | Acesso administrativo | Pendente |
| Role Médico | Acesso clínico limitado | Pendente |
| Role Receção | Acesso administrativo | Pendente |
| Role Financeiro | Acesso financeiro | Pendente |
| GRANT | Privilégio atribuído | Pendente |
| REVOKE | Privilégio retirado | Pendente |
| DELETE não autorizado | Erro 1142 | Pendente |
| Diagnóstico de outro médico | Erro 1644 | Pendente |
| Registo de atividades | Registo criado | Pendente |

## Evidências

As capturas de ecrã serão guardadas em:

evidencias/parte_IV/

## Conclusão

A conclusão dos testes depende da confirmação
dos resultados obtidos na instância real.
