$ErrorActionPreference = "Stop"

$Base = "C:\ASBD\MySQLClinica"

$Bin = "C:\Program Files\MySQL\MySQL Server 8.0\bin"

$MySQL = Join-Path $Bin "mysql.exe"

$Dump = Join-Path $Bin "mysqldump.exe"

$Binlog = Join-Path $Bin "mysqlbinlog.exe"

$CA = Join-Path $Base "certs\ca.pem"

$BackupRoot = Join-Path $Base "backups"

$Schemas = @(
    "gestao_clinica",
    "clinica_seguranca",
    "clinica_dba"
)

$ConexaoBackup = @(
    "--no-defaults",
    "--login-path=clinica_backup",
    "--host=127.0.0.1",
    "--port=3307",
    "--protocol=TCP",
    "--ssl-mode=VERIFY_IDENTITY",
    "--ssl-ca=$CA"
)

function Invoke-ClinicaSQL {

    param(
        [Parameter(Mandatory)]
        [string]$SQL
    )

    $Resultado = & $MySQL `
        @ConexaoBackup `
        --batch `
        --raw `
        --skip-column-names `
        "--execute=$SQL"

    if ($LASTEXITCODE -ne 0) {
        throw "Falha na consulta MySQL."
    }

    return $Resultado
}

function Confirmar-Instancia {

    if (-not (Test-Path $CA)) {
        throw "Certificado CA nao encontrado."
    }

    if (-not (Test-Path $MySQL)) {
        throw "Cliente MySQL nao encontrado."
    }

    $Resultado = Invoke-ClinicaSQL `
        "SELECT CONCAT(@@port,'|',@@datadir);"

    $Partes = "$Resultado".Split("|")

    if ($Partes.Count -ne 2) {
        throw "Identificacao da instancia invalida."
    }

    $Diretorio = $Partes[1].Replace("/", "\").TrimEnd("\")

    if (
        $Partes[0] -ne "3307" -or
        $Diretorio -ne "$Base\data"
    ) {
        throw "Instancia diferente de MySQLClinica."
    }
}

function Get-DataBackup {

    return Get-Date -Format "yyyyMMdd_HHmmss_fff"
}

function Save-Json {

    param(
        [object]$Dados,
        [string]$Caminho
    )

    $Json = $Dados | ConvertTo-Json -Depth 8

    $Utf8 = New-Object System.Text.UTF8Encoding($false)

    [System.IO.File]::WriteAllText(
        $Caminho,
        $Json,
        $Utf8
    )
}
