param(

    [ValidateSet(
        "daily",
        "weekly",
        "monthly",
        "manual"
    )]

    [string]$Tipo = "manual"

)

. "$PSScriptRoot\backup_common.ps1"

Confirmar-Instancia

$Inicio = Get-Date

$Data = Get-DataBackup

$Id = "clinica_${Tipo}_${Data}"

$Destino = Join-Path $BackupRoot $Tipo

$Staging = Join-Path "$BackupRoot\staging" $Id

$SQL = Join-Path $Staging "$Id.sql"

$Zip = Join-Path $Destino "$Id.zip"

$ZipTemporario = Join-Path $Staging "$Id.zip"

$Manifesto = Join-Path `
    "$BackupRoot\manifests" "$Id.json"

New-Item -ItemType Directory `
    -Path $Destino -Force | Out-Null

New-Item -ItemType Directory `
    -Path $Staging | Out-Null

try {

    $NaoInnoDB = Invoke-ClinicaSQL @"
SELECT COUNT(*)
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA IN (
    'gestao_clinica',
    'clinica_seguranca',
    'clinica_dba'
)
AND TABLE_TYPE = 'BASE TABLE'
AND ENGINE <> 'InnoDB';
"@

    if ([int]$NaoInnoDB -ne 0) {

        throw "Existem tabelas nao transacionais."

    }

    $LogBin = Invoke-ClinicaSQL `
        "SELECT @@GLOBAL.log_bin;"

    if ("$LogBin" -ne "1") {

        throw "Binary logs nao estao ativos."

    }

    $Argumentos = @(

        "--single-transaction",
        "--quick",

        "--routines",
        "--triggers",
        "--events",

        "--hex-blob",
        "--no-tablespaces",

        "--set-gtid-purged=OFF",
        "--source-data=2",

        "--default-character-set=utf8mb4",

        "--result-file=$SQL",

        "--databases"

    ) + $Schemas

    & $Dump `
        @ConexaoBackup `
        @Argumentos

    if ($LASTEXITCODE -ne 0) {

        throw "mysqldump terminou com erro."

    }

    if (
        -not (Test-Path $SQL) -or
        (Get-Item $SQL).Length -eq 0
    ) {

        throw "Backup SQL inexistente ou vazio."

    }

    $Coordenadas = Select-String `
        -Path $SQL `
        -Pattern "SOURCE_LOG_FILE|MASTER_LOG_FILE" |
        Select-Object -First 1

    if (-not $Coordenadas) {

        throw "Coordenadas PITR nao encontradas."

    }

    $HashSQL = (
        Get-FileHash $SQL -Algorithm SHA256
    ).Hash

    Compress-Archive `
        -LiteralPath $SQL `
        -DestinationPath $ZipTemporario `
        -CompressionLevel Optimal

    Move-Item `
        -LiteralPath $ZipTemporario `
        -Destination $Zip

    $HashZip = (
        Get-FileHash $Zip -Algorithm SHA256
    ).Hash

    $Fim = Get-Date

    $Dados = [ordered]@{

        id = $Id

        tipo = $Tipo

        estado = "CRIADO"

        servidor = "MySQLClinica"

        porta = 3307

        server_uuid = Invoke-ClinicaSQL `
            "SELECT @@server_uuid;"

        versao = Invoke-ClinicaSQL `
            "SELECT VERSION();"

        schemas = $Schemas

        inicio = $Inicio.ToString("o")

        fim = $Fim.ToString("o")

        duracao_segundos = [math]::Round(
            ($Fim - $Inicio).TotalSeconds, 2
        )

        ficheiro = "$Id.zip"

        caminho_relativo = "$Tipo\$Id.zip"

        tamanho_bytes = (Get-Item $Zip).Length

        sha256 = $HashZip

        sql_ficheiro = "$Id.sql"

        sql_sha256 = $HashSQL

        coordenadas_binlog = $Coordenadas.Line

    }

    Save-Json $Dados $Manifesto

    Remove-Item `
        -LiteralPath $SQL

    Remove-Item `
        -LiteralPath $Staging

    Write-Host "Backup concluido."

    Write-Host "ZIP: $Zip"

    Write-Host "SHA256: $HashZip"

    Write-Host "Manifesto: $Manifesto"

} catch {

    Write-Error "Falha no backup: $($_.Exception.Message)"

    # Preservar ficheiros parciais para diagnostico.
    exit 1

}
