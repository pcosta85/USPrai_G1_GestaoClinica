$ErrorActionPreference = "Stop"

$Base = "C:\ASBD\MySQLClinica"

Write-Host "===================================="
Write-Host "VALIDACAO DA PARTE VI"
Write-Host "===================================="

Write-Host "`n1. Servicos MySQL"

Get-Service *MySQL* |
    Select-Object Name, Status

Write-Host "`n2. Portas MySQL"

Get-NetTCPConnection `
    -LocalPort 3306,3307 `
    -State Listen `
    -ErrorAction SilentlyContinue |
    Select-Object `
        LocalAddress,
        LocalPort,
        OwningProcess

Write-Host "`n3. Teste porta 3307"

Test-NetConnection `
    127.0.0.1 `
    -Port 3307 `
    -InformationLevel Quiet

Write-Host "`n4. Teste porta 3306"

Test-NetConnection `
    127.0.0.1 `
    -Port 3306 `
    -InformationLevel Quiet

Write-Host "`n5. Diretorios"

$Pastas = @(

    "data",
    "logs",
    "logs\archive",

    "backups",
    "backups\daily",
    "backups\weekly",
    "backups\monthly",
    "backups\manual",
    "backups\manifests",

    "certs",
    "monitoring",
    "reports",
    "config_backup"

)

foreach ($Pasta in $Pastas) {

    $Caminho = Join-Path $Base $Pasta

    [PSCustomObject]@{

        Diretorio = $Pasta

        Existe = Test-Path $Caminho

    }

}

Write-Host "`n6. Certificado CA"

Test-Path "$Base\certs\ca.pem"

Write-Host "`n7. Ficheiro my.ini"

Test-Path "$Base\my.ini"

Write-Host "`n8. Relatorios"

Get-ChildItem "$Base\reports" `
    -File `
    -ErrorAction SilentlyContinue |
    Select-Object Name, LastWriteTime

Write-Host "`nValidacao concluida."

