param(

    [int]$LimiteMB = 50

)

$ErrorActionPreference = "Stop"

$Base = "C:\ASBD\MySQLClinica"

$MySQL = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"

$CA = Join-Path $Base "certs\ca.pem"

$Arquivo = Join-Path $Base "logs\archive"

if (-not (Test-Path $MySQL)) {
    throw "Cliente MySQL nao encontrado."
}

if (-not (Test-Path $CA)) {
    throw "Certificado CA nao encontrado."
}

New-Item -ItemType Directory `
    -Path $Arquivo -Force | Out-Null

$Argumentos = @(

    "--no-defaults",
    "--host=127.0.0.1",
    "--port=3307",
    "--protocol=TCP",
    "--user=root",
    "--password",
    "--ssl-mode=VERIFY_IDENTITY",
    "--ssl-ca=$CA",
    "--batch",
    "--skip-column-names"

)

function Invoke-MySQL {

    param([string]$SQL)

    $Resultado = & $MySQL `
        @Argumentos `
        "--execute=$SQL"

    if ($LASTEXITCODE -ne 0) {

        throw "Falha na operacao MySQL."

    }

    return $Resultado

}

$Porta = Invoke-MySQL "SELECT @@port;"

if ("$Porta" -ne "3307") {

    throw "Instancia incorreta."

}

$LogOutput = Invoke-MySQL `
    "SELECT @@GLOBAL.log_output;"

if ("$LogOutput" -ne "FILE") {

    throw "A rotacao requer log_output=FILE."

}

$Logs = @(

    @{
        Nome = "mysql-general.log"
        Variavel = "general_log"
        CaminhoVariavel = "general_log_file"
    },

    @{
        Nome = "mysql-slow.log"
        Variavel = "slow_query_log"
        CaminhoVariavel = "slow_query_log_file"
    }

)

foreach ($Log in $Logs) {

    $Nome = $Log.Nome

    $Variavel = $Log.Variavel

    $CaminhoVariavel = $Log.CaminhoVariavel

    $Caminho = Join-Path "$Base\logs" $Nome

    if (-not (Test-Path $Caminho)) {
        continue
    }

    $Tamanho = (Get-Item $Caminho).Length

    if ($Tamanho -lt ($LimiteMB * 1MB)) {

        Write-Host "$Nome abaixo do limite."

        continue

    }

    $CaminhoReal = Invoke-MySQL `
        "SELECT @@GLOBAL.$CaminhoVariavel;"

    $Normalizado = "$CaminhoReal".Replace("/", "\")

    if ($Normalizado -ne $Caminho) {

        throw "Caminho de log diferente do esperado."

    }

    $Estado = Invoke-MySQL `
        "SELECT @@GLOBAL.$Variavel;"

    if ("$Estado" -notin @("0", "1")) {

        throw "Estado do log invalido."

    }

    $Data = Get-Date -Format "yyyyMMdd_HHmmss"

    $Destino = Join-Path `
        $Arquivo "$Data-$Nome"

    try {

        Invoke-MySQL `
            "SET GLOBAL $Variavel = OFF;" |
            Out-Null

        Move-Item `
            -LiteralPath $Caminho `
            -Destination $Destino `
            -ErrorAction Stop

        Write-Host "Arquivado: $Destino"

    } finally {

        Invoke-MySQL `
            "SET GLOBAL $Variavel = $Estado;" |
            Out-Null

    }

}

Write-Host "`nRotacao concluida."
