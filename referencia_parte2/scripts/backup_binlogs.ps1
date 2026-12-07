. "$PSScriptRoot\backup_common.ps1"

Confirmar-Instancia

$Ativo = Invoke-ClinicaSQL `
    "SELECT @@GLOBAL.log_bin;"

if ("$Ativo" -ne "1") {
    throw "Binary logs desativados."
}

Invoke-ClinicaSQL `
    "FLUSH BINARY LOGS;" | Out-Null

$Status = Invoke-ClinicaSQL `
    "SHOW MASTER STATUS;"

$Atual = ("$Status" -split "`t")[0]

$BaseLog = Invoke-ClinicaSQL `
    "SELECT @@GLOBAL.log_bin_basename;"

$Diretorio = Split-Path "$BaseLog" -Parent

$UUID = Invoke-ClinicaSQL `
    "SELECT @@server_uuid;"

$Destino = Join-Path `
    "$BackupRoot\binlogs" "$UUID"

New-Item -ItemType Directory `
    -Path $Destino -Force | Out-Null

$Logs = Invoke-ClinicaSQL `
    "SHOW BINARY LOGS;"

foreach ($Linha in $Logs) {

    $Campos = $Linha -split "`t"

    $Nome = $Campos[0]

    $TamanhoEsperado = [long]$Campos[1]

    if ($Nome -eq $Atual) {
        continue
    }

    if ($Nome -notmatch '^[A-Za-z0-9_.-]+\.\d+$') {
        throw "Nome de binary log invalido."
    }

    $Origem = Join-Path $Diretorio $Nome

    $Final = Join-Path $Destino $Nome

    $Temporario = "$Final.partial"

    $Manifesto = "$Final.json"

    if (
        (Test-Path $Final) -and
        (Test-Path $Manifesto)
    ) {

        $Info = Get-Content `
            $Manifesto -Raw |
            ConvertFrom-Json

        $HashExistente = (
            Get-FileHash $Final -Algorithm SHA256
        ).Hash

        if (
            $HashExistente -ne $Info.sha256 -or
            (Get-Item $Final).Length -ne $TamanhoEsperado
        ) {
            throw "Arquivo existente invalido: $Nome"
        }

        continue

    }

    if (Test-Path $Final) {
        throw "Arquivo sem manifesto: $Nome"
    }

    Copy-Item `
        -LiteralPath $Origem `
        -Destination $Temporario

    if (
        (Get-Item $Temporario).Length `
            -ne $TamanhoEsperado
    ) {
        throw "Tamanho inesperado: $Nome"
    }

    $HashOrigem = (
        Get-FileHash $Origem -Algorithm SHA256
    ).Hash

    $HashCopia = (
        Get-FileHash $Temporario -Algorithm SHA256
    ).Hash

    if ($HashOrigem -ne $HashCopia) {
        throw "Falha de integridade: $Nome"
    }

    Move-Item `
        -LiteralPath $Temporario `
        -Destination $Final

    Save-Json @{

        ficheiro = $Nome

        server_uuid = "$UUID"

        porta = 3307

        tamanho_bytes = $TamanhoEsperado

        sha256 = $HashCopia

        arquivado_em = (Get-Date).ToString("o")

    } $Manifesto

    Write-Host "Arquivado: $Nome"
}

Write-Host "Arquivo dos binary logs concluido."
