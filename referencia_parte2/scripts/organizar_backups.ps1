$ErrorActionPreference = "Stop"

$Base = "C:\ASBD\MySQLClinica\backups"

$Manifestos = Join-Path $Base "manifests"

New-Item -ItemType Directory `
    -Path $Manifestos -Force | Out-Null

$Politica = @{

    daily = 7

    weekly = 28

    monthly = 365

    manual = 0

}

$Resultados = foreach ($Ficheiro in (

    Get-ChildItem $Base `
        -File `
        -Recurse |
        Where-Object {

            $_.Extension -in @(
                ".sql",
                ".zip",
                ".gz",
                ".dump"
            )

        }

)) {

    $Categoria = $Ficheiro.Directory.Name

    $Idade = [math]::Floor(

        ((Get-Date) -
        $Ficheiro.LastWriteTime).TotalDays

    )

    $Estado = "PRESERVAR"

    if ($Politica.ContainsKey($Categoria)) {

        $Retencao = $Politica[$Categoria]

        if (
            $Retencao -gt 0 -and
            $Idade -gt $Retencao
        ) {

            $Estado = "REVER_RETENCAO"

        }

    } else {

        $Categoria = "legacy"

    }

    $Hash = Get-FileHash `
        -LiteralPath $Ficheiro.FullName `
        -Algorithm SHA256

    [PSCustomObject]@{

        Ficheiro = $Ficheiro.Name

        Categoria = $Categoria

        Caminho = $Ficheiro.FullName

        Data = $Ficheiro.LastWriteTime

        TamanhoMB = [math]::Round(
            $Ficheiro.Length / 1MB, 2
        )

        IdadeDias = $Idade

        SHA256 = $Hash.Hash

        Estado = $Estado

    }

}

$Data = Get-Date -Format "yyyyMMdd_HHmmss"

$Destino = Join-Path `
    $Manifestos "inventario_$Data.csv"

$Resultados |
    Export-Csv `
        $Destino `
        -NoTypeInformation `
        -Encoding UTF8 `
        -Delimiter ";"

$Resultados |
    Select-Object `
        Ficheiro,
        Categoria,
        TamanhoMB,
        IdadeDias,
        Estado |
    Format-Table -AutoSize

Write-Host "`nInventario: $Destino"

Write-Host "Nenhum backup foi eliminado."
