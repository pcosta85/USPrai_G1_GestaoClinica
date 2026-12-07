$ErrorActionPreference = "Stop"

$Base = "C:\ASBD\MySQLClinica"

if (-not (Test-Path $Base)) {

    throw "Diretorio MySQLClinica nao encontrado."

}

$Drive = (Get-Item $Base).PSDrive.Name

$Disco = Get-PSDrive -Name $Drive

$Total = $Disco.Used + $Disco.Free

$Percentagem = if ($Total -gt 0) {

    [math]::Round(
        ($Disco.Used / $Total) * 100, 2
    )

} else {

    0

}

function Get-EstadoArmazenamento {

    param([double]$Percentagem)

    if ($Percentagem -ge 95) {
        return "CRITICO"
    }

    if ($Percentagem -ge 85) {
        return "ALERTA"
    }

    if ($Percentagem -ge 70) {
        return "ATENCAO"
    }

    return "NORMAL"

}

$Estado = Get-EstadoArmazenamento $Percentagem

Write-Host "===================================="
Write-Host "ARMAZENAMENTO MYSQLCLINICA"
Write-Host "===================================="

$Resumo = [PSCustomObject]@{

    DataHora = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

    Disco = $Drive

    TotalGB = [math]::Round($Total / 1GB, 2)

    UtilizadoGB = [math]::Round(
        $Disco.Used / 1GB, 2
    )

    LivreGB = [math]::Round(
        $Disco.Free / 1GB, 2
    )

    Percentagem = $Percentagem

    Estado = $Estado

}

$Resumo | Format-List

$Resultados = foreach ($Pasta in (
    Get-ChildItem $Base -Directory
)) {

    $Ficheiros = Get-ChildItem `
        $Pasta.FullName `
        -Recurse `
        -File `
        -Force `
        -ErrorAction Stop

    $Tamanho = (
        $Ficheiros |
        Measure-Object Length -Sum
    ).Sum

    [PSCustomObject]@{

        Diretorio = $Pasta.Name

        Ficheiros = @($Ficheiros).Count

        TamanhoMB = [math]::Round(
            $Tamanho / 1MB, 2
        )

        TamanhoGB = [math]::Round(
            $Tamanho / 1GB, 4
        )

    }

}

$Resultados |
    Sort-Object TamanhoMB -Descending |
    Format-Table -AutoSize

$Destino = Join-Path $Base "reports"

New-Item -ItemType Directory `
    -Path $Destino -Force | Out-Null

$Data = Get-Date -Format "yyyyMMdd_HHmmss"

$Resultados |
    Export-Csv `
        "$Destino\diretorios_$Data.csv" `
        -NoTypeInformation `
        -Encoding UTF8 `
        -Delimiter ";"

$Resumo |
    Export-Csv `
        "$Destino\disco_$Data.csv" `
        -NoTypeInformation `
        -Encoding UTF8 `
        -Delimiter ";"

$Resumo |
    ConvertTo-Json |
    Set-Content `
        "$Destino\disco_$Data.json" `
        -Encoding UTF8

Write-Host "`nRelatorios guardados em $Destino"
