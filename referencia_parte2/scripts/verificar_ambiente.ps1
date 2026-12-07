# ==========================================
# PROJETO: USPraia-G1-GestaoClinica
# VERIFICACAO DO AMBIENTE
# ==========================================

$ErrorActionPreference = "Continue"

$Projeto = Split-Path -Parent $PSScriptRoot

$Destino = Join-Path `
    $Projeto `
    "evidencias\01_instalacao"

New-Item `
    -ItemType Directory `
    -Path $Destino `
    -Force | Out-Null

$Data = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"

$Relatorio = Join-Path `
    $Destino `
    "ambiente_$Data.txt"

Start-Transcript -Path $Relatorio

try {

    Write-Host "===================================="
    Write-Host "USPraia-G1-GestaoClinica"
    Write-Host "VERIFICACAO DO AMBIENTE"
    Write-Host "===================================="

    Write-Host "`nDATA E HORA"

    Get-Date

    Write-Host "`nSISTEMA OPERATIVO"

    Get-CimInstance Win32_OperatingSystem |
        Select-Object Caption, Version, OSArchitecture

    Write-Host "`nPROCESSADOR"

    Get-CimInstance Win32_Processor |
        Select-Object Name, NumberOfCores

    Write-Host "`nMEMORIA RAM"

    Get-CimInstance Win32_ComputerSystem |
        Select-Object @{
            Name = "RAM_GB"
            Expression = {
                [math]::Round(
                    $_.TotalPhysicalMemory / 1GB,
                    2
                )
            }
        }

    Write-Host "`nARMAZENAMENTO"

    Get-PSDrive -PSProvider FileSystem |
        Select-Object Name, Used, Free

    Write-Host "`nPYTHON"

    $Python = Join-Path `
        $Projeto `
        ".venv\Scripts\python.exe"

    if (Test-Path $Python) {

        & $Python --version

        Write-Host "`nBIBLIOTECAS PYTHON"

        & $Python -m pip list

    } else {

        Write-Warning "Ambiente virtual nao encontrado."

    }

    Write-Host "`nGIT"

    if (Get-Command git -ErrorAction SilentlyContinue) {

        git --version

    }

    Write-Host "`nVISUAL STUDIO CODE"

    if (Get-Command code -ErrorAction SilentlyContinue) {

        code --version

    }

    Write-Host "`nSERVICOS MYSQL"

    Get-Service *mysql* `
        -ErrorAction SilentlyContinue |
        Select-Object Name, Status, DisplayName

    Write-Host "`nPORTAS MYSQL"

    Get-NetTCPConnection `
        -LocalPort 3306,3307 `
        -State Listen `
        -ErrorAction SilentlyContinue |
        Select-Object LocalPort, State

    Write-Host "`nVERIFICACAO CONCLUIDA"

} finally {

    Stop-Transcript

}

Write-Host "Relatorio guardado em:"

Write-Host $Relatorio
