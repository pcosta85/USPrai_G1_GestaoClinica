
# Política de Retenção

## 1. Objetivo

Controlar o crescimento dos logs,
relatórios e backups da instância
MySQLClinica.

## 2. Logs

- Error Log arquivado: 90 dias.
- Slow Query Log arquivado: 90 dias.
- General Log arquivado: 30 dias.

## 3. Backups

- Diário: 7 dias.
- Semanal: 28 dias.
- Mensal: 365 dias.
- Manual: revisão administrativa.

## 4. Relatórios

Retenção proposta de 90 dias.

## 5. Integridade

Os backups são inventariados
com hashes SHA-256.

## 6. Eliminação

A eliminação de ficheiros depende
de validação administrativa.

Não devem ser eliminados backups
necessários à recuperação.

## 7. Incidentes

Os ficheiros associados a incidentes
devem ser preservados até autorização
para o seu encerramento.

## 8. Binary Logs

A retenção dos binary logs será
definida juntamente com a política
de backup e recuperação da Parte VII.

## 9. Limitações

Os scripts da Parte VI identificam
ficheiros candidatos a revisão.

Não efetuam eliminação automática
de backups ou logs arquivados.
