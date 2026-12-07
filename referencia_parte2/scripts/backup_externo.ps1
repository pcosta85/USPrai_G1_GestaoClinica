param(

    [Parameter(Mandatory)]
    [string]$Destino

)

$ErrorActionPreference = "Stop"

$Origem = "C:\ASBD\MySQLClinica\backups"

if (-not (Test-Path $Destino)) {
    throw "Destino externo nao encontrado."
}

$OrigemReal = (
    Resolve-Path $Origem
).Path.TrimEnd("\")

$DestinoReal = (
    Resolve-Path $Destino
).Path.TrimEnd("\")

if (
    $DestinoReal.StartsWith(
        "$OrigemReal\",
        [StringComparison]::OrdinalIgnoreCase
    ) -or
    $DestinoReal -eq $OrigemReal
) {
    throw "Destino nao pode estar dentro da origem."
}

if (
    [System.IO.Path]::GetPathRoot($DestinoReal) `
        -eq [System.IO.Path]::GetPathRoot($OrigemReal)
) {
    throw "Utilizar outro volume de armazenamento."
}

robocopy `
    $OrigemReal `
    $DestinoReal `
    /E `
    /Z `
    /R:2 `
    /W:5 `
    /XD staging `
    /XF "*.partial"

$Codigo = $LASTEXITCODE

if ($Codigo -ge 8) {
    throw "Falha no Robocopy: $Codigo"
}

Write-Host "Copia externa concluida."

Write-Host "Verificar integridade no destino."

exit 0
