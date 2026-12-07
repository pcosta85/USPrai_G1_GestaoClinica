$Diretorio = "C:\ASBD\MySQLClinica\logs"

$ErrorLog = Join-Path $Diretorio "mysql-error.log"

$SlowLog = Join-Path $Diretorio "mysql-slow.log"

Write-Host "======================================"
Write-Host "ANALISE DE LOGS - MYSQLCLINICA"
Write-Host "======================================"

Write-Host "`nFicheiros de log:"

Get-ChildItem $Diretorio -File |
    Select-Object Name,
        LastWriteTime,
        @{
            Name = "TamanhoMB"
            Expression = {
                [math]::Round($_.Length / 1MB, 2)
            }
        } |
    Format-Table -AutoSize

if (Test-Path $ErrorLog) {

    Write-Host "`nErros e avisos recentes:" `
        -ForegroundColor Yellow

    Get-Content $ErrorLog -Tail 100 |
        Select-String `
            -Pattern "\[ERROR\]|\[Warning\]"
}

if (Test-Path $SlowLog) {

    Write-Host "`nTempos de consultas recentes:" `
        -ForegroundColor Cyan

    Get-Content $SlowLog -Tail 200 |
        Select-String -Pattern "Query_time:"
}

Write-Host "`nEstado do servico:"

Get-Service MySQLClinica

Write-Host "`nAnalise concluida."
