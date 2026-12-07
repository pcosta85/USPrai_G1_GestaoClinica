$ErrorActionPreference = "Stop"

$MySQLBin = "C:\Program Files\MySQL\MySQL Server 8.0\bin"

$MySQL = Join-Path $MySQLBin "mysql.exe"
$MySQLDump = Join-Path $MySQLBin "mysqldump.exe"

$Destino = "C:\ASBD\MySQLClinica\backups"

$Data = Get-Date -Format "yyyyMMdd_HHmmss"

$Ficheiro = Join-Path $Destino `
    "clinica_pre_parteV_$Data.sql"

New-Item -ItemType Directory `
    -Path $Destino -Force | Out-Null

if (-not (Test-Path $MySQLDump)) {
    throw "Executável mysqldump não encontrado."
}

Write-Host "Verificar a instância MySQLClinica"

$Porta = & $MySQL `
    --host=127.0.0.1 `
    --port=3307 `
    --protocol=TCP `
    --user=root `
    --password `
    --ssl-mode=REQUIRED `
    --batch `
    --skip-column-names `
    --execute="SELECT @@port;"

if ($LASTEXITCODE -ne 0 -or "$Porta" -ne "3307") {
    throw "Instância incorreta ou indisponível."
}

& $MySQLDump `
    --host=127.0.0.1 `
    --port=3307 `
    --protocol=TCP `
    --user=root `
    --password `
    --ssl-mode=REQUIRED `
    --single-transaction `
    --routines `
    --triggers `
    --events `
    --no-tablespaces `
    --set-gtid-purged=OFF `
    --databases `
        gestao_clinica `
        clinica_seguranca `
        clinica_dba `
    "--result-file=$Ficheiro"

if ($LASTEXITCODE -ne 0) {
    throw "O backup não foi concluído."
}

if ((Get-Item $Ficheiro).Length -eq 0) {
    throw "O ficheiro de backup está vazio."
}

Get-FileHash $Ficheiro -Algorithm SHA256 |
    Format-List

Write-Host "Backup criado em: $Ficheiro" `
    -ForegroundColor Green
