$ErrorActionPreference = "Stop"

$Base = "C:\ASBD\MySQLClinica"

Get-Service MySQLClinica -ErrorAction Stop |
    Out-Null

if (-not (Test-Path "$Base\data")) {
    throw "Diretorio da instancia nao encontrado."
}

$Pastas = @(
    "daily",
    "weekly",
    "monthly",
    "manual",
    "binlogs",
    "security",
    "manifests",
    "configuration",
    "staging"
)

foreach ($Pasta in $Pastas) {

    $Destino = Join-Path "$Base\backups" $Pasta

    New-Item -ItemType Directory `
        -Path $Destino -Force | Out-Null

    Write-Host "Disponivel: $Destino"
}

$Data = Get-Date -Format "yyyyMMdd_HHmmss"

Copy-Item `
    "$Base\my.ini" `
    "$Base\backups\configuration\my.ini.$Data.bak"

Write-Host "`nPreparacao concluida."
