
# Gestão de Armazenamento

## Projeto USPraia-G1-GestaoClinica

## 1. Objetivo

Administrar os recursos físicos e lógicos
da instância MySQLClinica, garantindo
a disponibilidade e integridade dos dados.

## 2. Infraestrutura

- Windows
- MySQL Community Server 8.0.45
- Serviço MySQLClinica
- Porta 3307
- Diretório C:\ASBD\MySQLClinica
- Sistema de ficheiros NTFS

## 3. Armazenamento lógico

O projeto utiliza três schemas:

- gestao_clinica
- clinica_seguranca
- clinica_dba

A estrutura prevista contém 22 tabelas.

## 4. Motor de armazenamento

O motor utilizado é InnoDB.

São consultados os tablespaces,
ficheiros físicos, índices e
informações de armazenamento.

## 5. Monitorização

A monitorização utiliza:

- INFORMATION_SCHEMA;
- PowerShell;
- Python;
- psutil;
- CustomTkinter.

## 6. Alertas

- Normal: inferior a 70%.
- Atenção: 70% a menos de 85%.
- Alerta: 85% a menos de 95%.
- Crítico: 95% ou superior.

## 7. Controlo de acessos

As views administrativas são
destinadas à role DBA.

O acesso aos ficheiros físicos
depende das permissões NTFS.

## 8. Preservação

Não são eliminados ou movimentados
ficheiros internos do InnoDB.

A instância MySQL na porta 3306
não é alterada.

## 9. Validação

Os resultados são documentados
através dos testes SQL, Python,
PowerShell e capturas de ecrã.
