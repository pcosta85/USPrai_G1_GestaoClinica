param(

    [Parameter(Mandatory)]
    [string[]]$Contas

)

. "$PSScriptRoot\backup_common.ps1"

$ConexaoAdmin = @(

    "--no-defaults",
    "--login-path=clinica_admin",
    "--host=127.0.0.1",
    "--port=3307",
    "--protocol=TCP",
    "--ssl-mode=VERIFY_IDENTITY",
    "--ssl-ca=$CA",
    "--batch",
    "--raw",
    "--skip-column-names"

)

function Invoke-AdminSQL {

    param([string]$SQL)

    $Resultado = & $MySQL `
        @ConexaoAdmin `
        "--execute=$SQL"

    if ($LASTEXITCODE -ne 0) {
        throw "Falha na consulta administrativa."
    }

    return $Resultado
}

$Identidade = Invoke-AdminSQL `
    "SELECT CONCAT(@@port,'|',@@datadir);"

if (
    "$Identidade".Replace("/", "\").TrimEnd("\") `
        -ne "3307|$Base\data"
) {
    throw "Instancia incorreta."
}

$Data = Get-DataBackup

$Destino = "$BackupRoot\security\seguranca_$Data.sql"

$Criacao = New-Object `
    'System.Collections.Generic.List[string]'

$Grants = New-Object `
    'System.Collections.Generic.List[string]'

$DefaultRoles = New-Object `
    'System.Collections.Generic.List[string]'

foreach ($Conta in $Contas) {

    if (
        $Conta -notmatch `
        '^[A-Za-z0-9_]+@[A-Za-z0-9_.:%-]+$'
    ) {

        throw "Conta invalida: $Conta"

    }

    $Partes = $Conta.Split("@")

    $User = $Partes[0]

    $HostConta = $Partes[1]

    if ($User -in @(
        "root",
        "mysql.sys",
        "mysql.session",
        "mysql.infoschema"
    )) {
        throw "Conta interna ou root nao permitida."
    }

    $ContaSQL = "'$User'@'$HostConta'"

    $Definicao = Invoke-AdminSQL `
        "SHOW CREATE USER $ContaSQL;"

    $Criacao.Add(
        "$Definicao".TrimEnd(";") + ";"
    )

    $Permissoes = Invoke-AdminSQL `
        "SHOW GRANTS FOR $ContaSQL;"

    foreach ($Permissao in $Permissoes) {

        $Grants.Add(
            "$Permissao".TrimEnd(";") + ";"
        )

    }

    $Roles = Invoke-AdminSQL @"
SELECT CONCAT(
    QUOTE(DEFAULT_ROLE_USER),
    '@',
    QUOTE(DEFAULT_ROLE_HOST)
)
FROM mysql.default_roles
WHERE USER = '$User'
AND HOST = '$HostConta';
"@

    if (@($Roles).Count -gt 0) {

        $Lista = $Roles -join ", "

        $DefaultRoles.Add(
            "SET DEFAULT ROLE $Lista TO $ContaSQL;"
        )

    }
}

$Linhas = @(

    "-- USPraia-G1-GestaoClinica",

    "-- Backup de seguranca CONFIDENCIAL",

    "-- Rever antes de restaurar",

    "-- Criacao de contas e roles"

) + $Criacao.ToArray() + @(

    "-- Privilegios e associacoes"

) + $Grants.ToArray() + @(

    "-- Roles predefinidas"

) + $DefaultRoles.ToArray()

$Utf8 = New-Object System.Text.UTF8Encoding($false)

[System.IO.File]::WriteAllLines(
    $Destino,
    [string[]]$Linhas,
    $Utf8
)

Get-FileHash `
    $Destino `
    -Algorithm SHA256

Write-Host "Backup de seguranca: $Destino"
