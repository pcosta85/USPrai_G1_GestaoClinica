# Configuração das ligações MySQL — Portas 3307 e 3308

**Projeto:** USPraia-G1-GestaoClinica  
**Instituição:** Universidade de Santiago — ASBD  
**Ano letivo:** 2026/2027  
**Ambiente:** Windows, MySQL 8.0.45, PowerShell, VS Code e MySQL Workbench

> Este guia pressupõe que as duas instâncias já estão instaladas. Não recria serviços, não inicializa diretórios de dados e não elimina bases de dados. A instância original 3306 permanece independente.

## 1. Arquitetura

| Parâmetro | Instância principal | Instância de recuperação |
|---|---|---|
| Serviço | MySQLClinica | MySQLClinicaRecovery |
| Host | 127.0.0.1 | 127.0.0.1 |
| Porta | 3307 | 3308 |
| Server ID previsto | 3307 | 3308 |
| Diretório de dados | `C:\ASBD\MySQLClinica\data` | `C:\ASBD\MySQLClinicaRecovery\data` |
| Segurança | TLS | TLS |
| Finalidade | Gestão clínica | Restauro e testes |

## 2. Verificar serviços e portas

Abrir o PowerShell como administrador:

```powershell
Get-Service *MySQL*
Get-Service MySQLClinica, MySQLClinicaRecovery
Get-CimInstance Win32_Service |
    Where-Object { $_.Name -in 'MySQLClinica','MySQLClinicaRecovery' } |
    Select-Object Name, State, StartName, PathName
```

Se os serviços existirem e estiverem parados, iniciar apenas os serviços do projeto:

```powershell
Start-Service MySQLClinica
Start-Service MySQLClinicaRecovery
```

Verificar a escuta e conectividade TCP:

```powershell
Get-NetTCPConnection -LocalPort 3307,3308 -State Listen
Test-NetConnection 127.0.0.1 -Port 3307
Test-NetConnection 127.0.0.1 -Port 3308
```

Resultado esperado: `TcpTestSucceeded : True`. Este teste não comprova autenticação MySQL.

## 3. Definir executáveis e certificados

```powershell
$MySQL = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
$ConfigEditor = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql_config_editor.exe"
$CA3307 = "C:\ASBD\MySQLClinica\certs\ca.pem"
$CA3308 = "C:\ASBD\MySQLClinicaRecovery\certs\ca.pem"

Test-Path $MySQL
Test-Path $ConfigEditor
Test-Path $CA3307
Test-Path $CA3308
```

Os caminhos devem devolver `True`. Se necessário, confirme o caminho real antes de continuar. Execute os comandos PowerShell na mesma sessão para conservar as variáveis.

## 4. Ligação à porta 3307

```powershell
& $MySQL `
    --protocol=TCP `
    --host=127.0.0.1 `
    --port=3307 `
    --user=root `
    --password `
    --ssl-mode=VERIFY_IDENTITY `
    "--ssl-ca=$CA3307"
```

Introduza a palavra-passe da instância principal. Se `root` não estiver autorizado a ligar-se por TCP local, utilize a conta administrativa já autorizada.

No terminal `mysql>`:

```sql
SELECT VERSION() AS versao,
       @@port AS porta,
       @@server_id AS server_id,
       @@datadir AS diretorio,
       CURRENT_USER() AS conta;
SHOW DATABASES;
SHOW SESSION STATUS LIKE 'Ssl_cipher';
SHOW SESSION STATUS LIKE 'Ssl_version';
EXIT;
```

Confirme a porta 3307, o diretório principal e uma cifra TLS não vazia.

## 5. Ligação à porta 3308

```powershell
& $MySQL `
    --protocol=TCP `
    --host=127.0.0.1 `
    --port=3308 `
    --user=root `
    --password `
    --ssl-mode=VERIFY_IDENTITY `
    "--ssl-ca=$CA3308"
```

Introduza a palavra-passe da instância Recovery, que pode ser diferente da principal.

```sql
SELECT VERSION() AS versao,
       @@port AS porta,
       @@server_id AS server_id,
       @@datadir AS diretorio,
       CURRENT_USER() AS conta;
SHOW DATABASES;
SHOW SESSION STATUS LIKE 'Ssl_cipher';
SHOW SESSION STATUS LIKE 'Ssl_version';
EXIT;
```

Confirme a porta 3308, o diretório de recuperação e uma cifra TLS não vazia. Uma instância ainda não restaurada poderá não apresentar os três schemas.

**Nota TLS:** `VERIFY_IDENTITY` exige uma cadeia de certificados válida e correspondência da identidade com o nome/IP do servidor. Se falhar, confirme a CA e a identidade do certificado; não desative a segurança para contornar o problema.

## 6. Criar as ligações no MySQL Workbench

1. Abra o Workbench e clique em **+** junto de **MySQL Connections**.
2. Configure os parâmetros seguintes para cada ligação.

| Campo | Principal | Recuperação |
|---|---|---|
| Connection Name | MySQLClinica - 3307 | MySQLClinicaRecovery - 3308 |
| Connection Method | Standard (TCP/IP) | Standard (TCP/IP) |
| Hostname | 127.0.0.1 | 127.0.0.1 |
| Port | 3307 | 3308 |
| Username | root (ou administrador autorizado) | root (ou administrador autorizado) |
| Password | Palavra-passe da instância | Palavra-passe da instância |
| Default Schema | gestao_clinica (se existir) | Deixar vazio |

3. No separador **SSL**, configure:

| Campo | 3307 | 3308 |
|---|---|---|
| Use SSL | Require and Verify Identity | Require and Verify Identity |
| SSL CA File | `C:\ASBD\MySQLClinica\certs\ca.pem` | `C:\ASBD\MySQLClinicaRecovery\certs\ca.pem` |
| SSL CERT File | Vazio, salvo se exigido certificado de cliente | Vazio, salvo se exigido certificado de cliente |
| SSL KEY File | Vazio, salvo se exigida chave de cliente | Vazio, salvo se exigida chave de cliente |

4. Clique em **Test Connection** e, se bem-sucedido, clique em **OK**.
5. Abra cada ligação e execute `SELECT @@port, @@datadir;` para confirmar a instância correta.

## 7. Configurar perfis login-path (opcional)

Verifique os perfis existentes antes de criar novos. Preserve os perfis que já funcionam, incluindo `clinica_backup`.

```powershell
& $ConfigEditor print --all
```

Criar apenas os perfis em falta, utilizando as credenciais administrativas autorizadas:

```powershell
& $ConfigEditor set `
    --login-path=clinica_admin `
    --host=127.0.0.1 `
    --port=3307 `
    --user=root `
    --password
```

```powershell
& $ConfigEditor set `
    --login-path=clinica_recovery `
    --host=127.0.0.1 `
    --port=3308 `
    --user=root `
    --password
```

Listar os perfis:

```powershell
& $ConfigEditor print --all
```

Utilizar o perfil principal:

```powershell
& $MySQL --login-path=clinica_admin --protocol=TCP --host=127.0.0.1 --port=3307 --ssl-mode=VERIFY_IDENTITY "--ssl-ca=$CA3307"
```

Utilizar o perfil Recovery (depois de sair com `EXIT;`):

```powershell
& $MySQL --login-path=clinica_recovery --protocol=TCP --host=127.0.0.1 --port=3308 --ssl-mode=VERIFY_IDENTITY "--ssl-ca=$CA3308"
```

O ficheiro de login utiliza ofuscação; deve permanecer protegido no perfil Windows e não deve ser publicado no GitHub.

## 8. Verificar os utilizadores da aplicação

| Perfil | Utilizador MySQL |
|---|---|
| DBA | clinica_dba01 |
| Médico | clinica_medico01 |
| Rececionista | clinica_recepcao01 |
| Financeiro | clinica_financeiro01 |

As contas acima pertencem normalmente à instância 3307. Substitua o valor de `$Utilizador` para testar cada conta, uma de cada vez:

```powershell
$Utilizador = "clinica_dba01"
& $MySQL `
    --protocol=TCP `
    --host=127.0.0.1 `
    --port=3307 `
    "--user=$Utilizador" `
    --password `
    --ssl-mode=VERIFY_IDENTITY `
    "--ssl-ca=$CA3307"
```

```sql
SELECT USER() AS utilizador,
       CURRENT_USER() AS conta_mysql,
       CURRENT_ROLE() AS role_ativa,
       @@port AS porta;
SHOW GRANTS;
EXIT;
```

## 9. Verificar os schemas

Executar separadamente em ambas as ligações com uma conta administrativa:

```sql
SELECT @@port AS porta,
       TABLE_SCHEMA AS schema_nome,
       TABLE_TYPE AS tipo,
       COUNT(*) AS total
FROM information_schema.TABLES
WHERE TABLE_SCHEMA IN (
    'gestao_clinica',
    'clinica_seguranca',
    'clinica_dba'
)
GROUP BY TABLE_SCHEMA, TABLE_TYPE
ORDER BY TABLE_SCHEMA, TABLE_TYPE;
```

| Schema | Tabelas previstas 3307 | Tabelas após restauro completo 3308 |
|---|---:|---:|
| gestao_clinica | 9 | 9 |
| clinica_seguranca | 7 | 7 |
| clinica_dba | 6 | 6 |
| **Total** | **22** | **22** |

A auditoria do ZIP encontrou 16 views no dump de referência e 22 nos modelos Workbench. Confirme a contagem real no servidor. Os números acima referem-se apenas às tabelas base.

## 10. Funções rápidas PowerShell (opcional)

Depois de configurar os perfis login-path, execute:

```powershell
function Connect-Clinica {
    $exe = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
    & $exe --login-path=clinica_admin --protocol=TCP --host=127.0.0.1 --port=3307 --ssl-mode=VERIFY_IDENTITY --ssl-ca="C:\ASBD\MySQLClinica\certs\ca.pem"
}

function Connect-ClinicaRecovery {
    $exe = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
    & $exe --login-path=clinica_recovery --protocol=TCP --host=127.0.0.1 --port=3308 --ssl-mode=VERIFY_IDENTITY --ssl-ca="C:\ASBD\MySQLClinicaRecovery\certs\ca.pem"
}
```

Porta 3307:

```powershell
Connect-Clinica
```

Porta 3308:

```powershell
Connect-ClinicaRecovery
```

As funções ficam disponíveis apenas na sessão atual do PowerShell.

## 11. Diagnóstico de erros

| Erro | Verificação recomendada |
|---|---|
| Serviço não encontrado | Confirmar a instalação e o nome; não inicializar o diretório existente. |
| Erro 2003 / TCP falhou | Verificar serviço e porta em escuta. |
| Erro 1045 ou 1130 | Confirmar credenciais, conta e host autorizado na instância correta. |
| Erro TLS | Confirmar CA, validade e identidade do certificado. |
| Porta incorreta | Sair e voltar a ligar com porta explícita. |
| Schemas ausentes em 3308 | Confirmar se o restauro já foi executado. |

## 12. Evidências para o enunciado

| Atividade | Evidência |
|---|---|
| 1 — Instalação e configuração | Serviços, porta, server ID e diretórios |
| 2 — Base de dados | Listagem dos schemas e objetos |
| 4 — Controlo de acessos | Identidade, roles e privilégios |
| 5 — Segurança | TLS, cifra e versão negociada |
| 7 — Backup e recuperação | Identificação da instância isolada 3308 |
| 8 — Interface | Ligação ao MySQL, a validar na aplicação |
| 9 — Disponibilidade | Serviços e acessibilidade TCP |

- [ ] Confirmar serviços das duas instâncias.
- [ ] Confirmar portas 3307 e 3308.
- [ ] Testar autenticação em ambas.
- [ ] Validar TLS e identidade.
- [ ] Guardar evidências das ligações Workbench.
- [ ] Confirmar schemas e roles.

Guardar evidências sem palavras-passe, tokens, chaves privadas ou dados clínicos reais. Os resultados esperados devem ser confirmados no computador Windows.

## 13. Referências oficiais

- [MySQL 8.0 — Opções de ligação](https://dev.mysql.com/doc/refman/8.0/en/connection-options.html)
- [MySQL 8.0 — Ligações encriptadas](https://dev.mysql.com/doc/refman/8.0/en/using-encrypted-connections.html)
- [MySQL Workbench — Standard TCP/IP](https://dev.mysql.com/doc/workbench/en/wb-mysql-connections-methods-standard.html)
- [MySQL 8.0 — mysql_config_editor](https://dev.mysql.com/doc/refman/8.0/en/mysql-config-editor.html)

---

**Conclusão:** os procedimentos permitem estabelecer e verificar as ligações existentes sem modificar os schemas, a aplicação ou a instância original 3306. A validação operacional deve ser realizada no ambiente Windows do projeto.
