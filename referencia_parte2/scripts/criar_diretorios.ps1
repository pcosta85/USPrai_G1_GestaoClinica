$ErrorActionPreference = "Stop"

$Base = "C:\ASBD\MySQLClinica"

$Servico = Get-Service `
    -Name MySQLClinica `
    -ErrorAction Stop

if (-not (Test-Path "$Base\data")) {

    throw "Diretorio de dados existente nao encontrado."

}

if (-not (Test-Path "$Base\my.ini")) {

    throw "Ficheiro my.ini nao encontrado."

}

$Pastas = @(

    "logs\archive",

    "backups\daily",
    "backups\weekly",
    "backups\monthly",
    "backups\manual",
    "backups\manifests",

    "certs",
    "import_export",

    "monitoring",
    "reports",
    "config_backup"

)

foreach ($Pasta in $Pastas) {

    $Destino = Join-Path $Base $Pasta

    if (-not (Test-Path $Destino)) {

        New-Item -ItemType Directory `
            -Path $Destino -Force | Out-Null

        Write-Host "Criado: $Destino" `
            -ForegroundColor Green

    } else {

        Write-Host "Existente: $Destino"

    }

}

$Data = Get-Date -Format "yyyyMMdd_HHmmss"

Copy-Item `
    "$Base\my.ini" `
    "$Base\config_backup\my.ini.$Data.bak"

Write-Host "`nEstrutura administrativa criada."

Get-ChildItem $Base -Directory |
    Select-Object Name, FullName
