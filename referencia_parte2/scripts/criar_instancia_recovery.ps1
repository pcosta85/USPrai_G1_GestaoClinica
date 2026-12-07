$ErrorActionPreference = "Stop"

$Base = "C:\ASBD\MySQLClinicaRecovery"

$MySQLD = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqld.exe"

$Servico = "MySQLClinicaRecovery"

$Config = "$Base\my.ini"

if (
    Get-Service $Servico `
        -ErrorAction SilentlyContinue
) {
    throw "Servico de recuperacao ja existe."
}

if (
    Get-NetTCPConnection `
        -LocalPort 3308 `
        -State Listen `
        -ErrorAction SilentlyContinue
) {
    throw "Porta 3308 ocupada."
}

if (Test-Path $Base) {
    throw "Diretorio ja existe. Nao reinicializar."
}

$Pastas = @(
    $Base,
    "$Base\data",
    "$Base\logs",
    "$Base\certs",
    "$Base\restore"
)

foreach ($Pasta in $Pastas) {

    New-Item `
        -ItemType Directory `
        -Path $Pasta | Out-Null

}

Copy-Item `
    "$PSScriptRoot\..\config\recovery.my.example.ini" `
    $Config

# A inicializacao deve ocorrer antes de ativar
# os caminhos dos certificados.

$Bootstrap = "$Base\bootstrap.ini"

@"
[mysqld]
basedir="C:/Program Files/MySQL/MySQL Server 8.0"
datadir="C:/ASBD/MySQLClinicaRecovery/data"
port=3308
mysqlx=OFF
"@ | Set-Content $Bootstrap -Encoding ASCII

& $MySQLD `
    "--defaults-file=$Bootstrap" `
    --initialize `
    --console

if ($LASTEXITCODE -ne 0) {
    throw "Falha na inicializacao."
}

Write-Host "`nInstancia inicializada."

Write-Host "Guardar a senha temporaria do root."

Write-Host "Configurar certificados TLS antes de iniciar."

Write-Host "Nao executar novamente este script."
