
# Estrutura Física MySQLClinica

## Diretório principal

C:\ASBD\MySQLClinica

## Diretórios

| Diretório | Finalidade |
|-----------|------------|
| data | Dados físicos MySQL |
| logs | Registos do servidor |
| logs/archive | Logs arquivados |
| backups | Cópias de segurança |
| certs | Certificados TLS |
| import_export | Importação e exportação |
| monitoring | Monitorização |
| reports | Relatórios técnicos |
| config_backup | Cópias da configuração |

## Ficheiros internos

- ibdata1
- mysql.ibd
- Ficheiros .ibd
- Redo Logs
- Undo Tablespaces
- Temporary Tablespaces
- Binary Logs, quando ativos

## Segurança

O acesso aos diretórios físicos
é controlado por permissões NTFS.

Os ficheiros internos são geridos
exclusivamente pelo MySQL.

## Manutenção

Não devem ser efetuadas alterações
manuais aos ficheiros internos
com o serviço MySQL em execução.

## Instância independente

Todas as operações administrativas
são destinadas ao serviço MySQLClinica,
porta 3307.
