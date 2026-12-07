param(

    [Parameter(Mandatory)]
    [string]$Manifesto

)

. "$PSScriptRoot\backup_common.ps1"

$Recovery = "C:\ASBD\MySQLClinicaRecovery"

$RecoveryCA = "$Recovery\certs\ca.pem"

$ConexaoRecovery = @(

    "--no-defaults",
    "--login-path=clinica_recovery",
    "--host=127.0.0.1",
    "--port=3308",
    "--protocol=TCP",
    "--ssl-mode=VERIFY_IDENTITY",
    "--ssl-ca=$RecoveryCA"

)

function Invoke-RecoverySQL {

    param([string]$SQL)

    $Resultado = & $MySQL `
        @ConexaoRecovery `
        --batch `
        --skip-column-names `
        "--execute=$SQL"

    if ($LASTEXITCODE -ne 0) {
        throw "Falha na instancia de recuperacao."
    }

    return $Resultado

}

$Identidade = Invoke-RecoverySQL `
    "SELECT CONCAT(@@port,'|',@@datadir);"

$Normalizado = "$Identidade".Replace("/", "\").TrimEnd("\")

if ($Normalizado -ne "3308|$Recovery\data") {
    throw "Destino de restauro incorreto."
}

$Existentes = Invoke-RecoverySQL @"
SELECT COUNT(*)
FROM INFORMATION_SCHEMA.SCHEMATA
WHERE SCHEMA_NAME IN (
    'gestao_clinica',
    'clinica_seguranca',
    'clinica_dba'
);
"@

if ([int]$Existentes -ne 0) {

    throw "Schemas ja existentes. Restauro interrompido."

}

& "$PSScriptRoot\verificar_backup.ps1" `
    -Manifesto $Manifesto

$Dados = Get-Content `
    -LiteralPath $Manifesto `
    -Raw |
    ConvertFrom-Json

$Zip = Join-Path `
    "$BackupRoot\$($Dados.tipo)" `
    $Dados.ficheiro

$Pasta = Join-Path `
    "$Recovery\restore" `
    ([guid]::NewGuid().ToString())

New-Item `
    -ItemType Directory `
    -Path $Pasta | Out-Null

Expand-Archive `
    -LiteralPath $Zip `
    -DestinationPath $Pasta

$SQL = Join-Path $Pasta $Dados.sql_ficheiro

$SQLNormalizado = $SQL.Replace("\", "/")

$Inicio = Get-Date

& $MySQL `
    @ConexaoRecovery `
    --default-character-set=utf8mb4 `
    --binary-mode `
    "--execute=source $SQLNormalizado"

if ($LASTEXITCODE -ne 0) {

    throw "Restauro incompleto. Preservar para diagnostico."

}

$Fim = Get-Date

$Total = Invoke-RecoverySQL @"
SELECT COUNT(*)
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA IN (
    'gestao_clinica',
    'clinica_seguranca',
    'clinica_dba'
)
AND TABLE_TYPE = 'BASE TABLE';
"@

Write-Host "Restauro concluido."

Write-Host "Tabelas recuperadas: $Total"

Write-Host "Duracao: $(($Fim - $Inicio).TotalSeconds) segundos"

if ([int]$Total -ne 22) {

    Write-Warning "Total diferente das 22 tabelas previstas."

}
