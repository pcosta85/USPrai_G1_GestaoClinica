# USPraia-G1 — Atualização DBA v1.0.4

## Funcionalidades
- Utilizadores: consulta da view de administração (sem hashes), perfis e permissões.
  Criação/alteração de contas MySQL e redefinição de credenciais continuam
  procedimentos administrativos separados; este patch não as modifica.
- Auditoria: acessos, atividades e índice de alterações (utilizador, operação e
  registo; não expõe os valores JSON).
- Incidentes: criação, prioridade, alteração de estado e solução.
- Monitorização: amostra de CPU, RAM e disco da instância local, número de
  conexões MySQL (Threads_connected) e instante de registo. Não é recolha contínua.
- Armazenamento: totais por schema e detalhe por tabela.
- Backups: criação de dump lógico dos três schemas, pelo login-path clinica_backup
  já configurado, TLS VERIFY_IDENTITY. Regista nome, tamanho, caminho e SHA-256
  após sucesso. Verificação do SHA-256 de ficheiro registado dentro de
  C:\ASBD\MySQLClinica\backups. Uma falha é apresentada ao operador; não cria
  registo de sucesso falso. Um dump concluído cujo registo na BD falhe é
  conservado no disco e o caminho apresentado.
- Restauros: consulta e registo do resultado de teste externo efectivamente
  realizado em MySQLClinicaRecovery:3308; não executa importação, não altera a
  instância de recuperação e não prova por si só o restauro.
- Versão da interface: 1.0.4.

O dump lógico inclui dados, rotinas, triggers e eventos dos três schemas.
Não inclui contas/roles MySQL, binary logs, PITR, tarefas agendadas ou informações
de outros schemas. Esses procedimentos da Parte VII continuam separados.
Sem DDL de tabelas, sem DROP, sem reinstalação nem alterações de outros perfis.
Os ficheiros de dump contêm informação sensível; conservar na pasta protegida
existente, não publicar em GitHub. Confirmar espaço disponível e ACL NTFS.
Não executar DDL concorrente durante o dump. Não fechar abruptamente a aplicação
durante a criação. A operação pode demorar e exige privilégios adequados
da conta de backup; se falhar, não elevar indiscriminadamente os privilégios.

## 1. Pré-requisitos
Atualizações 1.0.1, 1.0.2, 1.0.3 e 1.0.3.1 instaladas.
Python 3.12 e .venv do projeto, MySQLClinica local 3307, CA existente.
Conta DBA app dba_teste e clinica_dba01, sem redefinição de passwords.
Utilizar a pasta de extração real do ZIP.

## 2. Verificar e aplicar as permissões
Com root na instância correta, verificar SELECT @@port, CURRENT_USER();
e SHOW GRANTS FOR 'role_clinica_dba'@'localhost';
Executar 01_permissoes_dba.sql apenas na instância 3307. Contém GRANT de
leitura aos objetos necessários e escrita limitada às colunas dos registos
operacionais, sem DELETE, gestão de contas ou privilégios globais.
Não revoga privilégios previamente existentes. Caso o esquema real difira
da referência, parar no primeiro erro e enviar a mensagem; não recriar tabelas.

Exemplo PowerShell (depois de definir $Atualizacao):
```powershell
$MySQL = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
$Sql = Get-Content "$Atualizacao\01_permissoes_dba.sql" -Raw -Encoding UTF8
& $MySQL --host=127.0.0.1 --port=3307 --protocol=TCP --user=root --password --ssl-mode=VERIFY_IDENTITY --ssl-ca="C:\ASBD\MySQLClinica\certs\ca.pem" "--execute=$Sql"
if ($LASTEXITCODE -ne 0) { throw "Verifique o erro SQL antes de continuar." }
```

## 3. Instalação do código
Fechar a aplicação. No PowerShell:
```powershell
$Projeto = "C:\Users\EDEC\Projectos\Universidade\ASBD\USPraia-G1-GestaoClinica-Final-v1.0.0"
$Atualizacao = Join-Path $Projeto "USPraia-G1-Atualizacao-DBA-v1.0.4"
Set-Location $Projeto
& ".\.venv\Scripts\python.exe" "$Atualizacao\aplicar_dba.py" "$Projeto"
if ($LASTEXITCODE -ne 0) { throw "Instalação não concluída." }
& ".\.venv\Scripts\python.exe" main.py
```
Cria backup_codigo_dba_* com main.py anterior; preserva os formulários clínicos
e o app/modules.py. Reaplicação idempotente. Para reverter o código, fechar a
aplicação, restaurar main.py do backup e remover só os dois novos ficheiros
dba_interface.py e dba_servicos.py de app/forms. Os registos persistidos e
privilégios concedidos não são revertidos por essa reversão.

## 4. Validar
Na sessão MySQL DBA da porta 3307, executar 02_testes_leitura_dba.sql.
Na interface:
1. Utilizadores > Perfis / permissões; confirmar perfis.
2. Auditoria > Atividades e Alterações; verificar os acessos recentes.
3. Incidentes > Novo incidente: 'Teste académico DBA', descrição fictícia,
   prioridade MEDIA. Selecionar o novo registo > Alterar estado > RESOLVIDO,
   solução de teste preenchida.
4. Monitorização > Registar indicadores; confirmar nova amostra.
5. Armazenamento > Detalhe por tabela.
6. Backups > Criar backup, se login-path estiver validado e houver espaço.
   Selecionar o novo registo > Verificar SHA-256.
7. Restauros > Registar teste externo apenas após recuperação efetivamente
   realizada e verificada na instância 3308. Não declarar sucesso fictício.
8. Confirmar que Médico/Receção/Financeiro não obtêm os módulos DBA.

Testes unitários:
```powershell
& "$Projeto\.venv\Scripts\python.exe" -m unittest discover -s "$Atualizacao" -p "test_dba.py" -v
```
A instalação/compilação e 10 testes simulados passaram na cópia de preparação.
A integração gráfica, os GRANT e o dump ainda requerem teste na instância
Windows real. A gravação automática de faturas anterior também requer
confirmação, se ainda não foi efetuada.
