param(

    [Parameter(Mandatory)]
    [string]$Manifesto

)

. "$PSScriptRoot\backup_common.ps1"

$Dados = Get-Content `
    -LiteralPath $Manifesto `
    -Raw |
    ConvertFrom-Json

if ($Dados.porta -ne 3307) {
    throw "Origem do backup invalida."
}

if ($Dados.tipo -notin @(
    "daily",
    "weekly",
    "monthly",
    "manual"
)) {
    throw "Categoria invalida."
}

if (
    $Dados.ficheiro -notmatch `
    '^clinica_[A-Za-z0-9_]+\.zip$'
) {
    throw "Nome de ficheiro invalido."
}

$Zip = Join-Path `
    "$BackupRoot\$($Dados.tipo)" `
    $Dados.ficheiro

if (-not (Test-Path $Zip)) {
    throw "Backup nao encontrado."
}

$Hash = (
    Get-FileHash $Zip -Algorithm SHA256
).Hash

if ($Hash -ne $Dados.sha256) {
    throw "ERRO: SHA256 diferente do manifesto."
}

$Temp = Join-Path `
    "$BackupRoot\staging" `
    ([guid]::NewGuid().ToString())

New-Item -ItemType Directory `
    -Path $Temp | Out-Null

try {

    Expand-Archive `
        -LiteralPath $Zip `
        -DestinationPath $Temp

    if (
        $Dados.sql_ficheiro -notmatch `
        '^clinica_[A-Za-z0-9_]+\.sql$'
    ) {
        throw "Nome SQL invalido."
    }

    $SQL = Join-Path $Temp $Dados.sql_ficheiro

    $HashSQL = (
        Get-FileHash $SQL -Algorithm SHA256
    ).Hash

    if ($HashSQL -ne $Dados.sql_sha256) {

        throw "Conteudo SQL diferente do manifesto."

    }

    Write-Host "ZIP: OK" -ForegroundColor Green

    Write-Host "SQL: OK" -ForegroundColor Green

    Write-Host "SHA256: OK" -ForegroundColor Green

    Write-Host "Backup verificado."

} finally {

    Remove-Item `
        -LiteralPath $Temp `
        -Recurse `
        -Force

}
