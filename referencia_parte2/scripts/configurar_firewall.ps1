# Executar como administrador

$ErrorActionPreference = "Stop"

$NomeRegra = "ASBD-MySQLClinica-Bloquear-3307"

$Regra = Get-NetFirewallRule `
    -Name $NomeRegra `
    -ErrorAction SilentlyContinue

if (-not $Regra) {

    New-NetFirewallRule `
        -Name $NomeRegra `
        -DisplayName "ASBD - Bloquear acesso externo MySQLClinica" `
        -Direction Inbound `
        -Protocol TCP `
        -LocalPort 3307 `
        -Action Block `
        -Profile Any

} else {

    Write-Host "A regra já existe."

}

Get-NetFirewallRule -Name $NomeRegra |
    Format-List DisplayName, Enabled, Direction, Action
