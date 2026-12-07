$ErrorActionPreference = "Stop"

$Base = "C:\ASBD\MySQLClinica"

$Servico = Get-CimInstance Win32_Service `
    -Filter "Name='MySQLClinica'"

if (-not $Servico) {

    throw "Servico MySQLClinica nao encontrado."

}

Write-Host "===================================="
Write-Host "PERMISSOES NTFS - MYSQLCLINICA"
Write-Host "===================================="

Write-Host "`nConta do servico:"

$Servico |
    Select-Object Name, State, StartName

$Pastas = @(

    "data",
    "logs",
    "backups",
    "certs",
    "import_export",
    "monitoring",
    "reports",
    "config_backup"

)

foreach ($Pasta in $Pastas) {

    $Caminho = Join-Path $Base $Pasta

    if (Test-Path $Caminho) {

        Write-Host "`nDiretorio: $Caminho" `
            -ForegroundColor Cyan

        Get-Acl $Caminho |
            Select-Object -ExpandProperty Access |
            Select-Object `
                IdentityReference,
                FileSystemRights,
                AccessControlType,
                IsInherited |
            Format-Table -AutoSize

    }

}

Write-Host "`nPermissoes do my.ini:"

icacls "$Base\my.ini"

Write-Host "`nVerificacao concluida."
