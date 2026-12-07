$ErrorActionPreference = "Stop"

$Utilizador = (
    [System.Security.Principal.WindowsIdentity]::GetCurrent()
).Name

$ScriptBackup = (
    Resolve-Path "$PSScriptRoot\backup_completo.ps1"
).Path

$ScriptBinlog = (
    Resolve-Path "$PSScriptRoot\backup_binlogs.ps1"
).Path

$Principal = New-ScheduledTaskPrincipal `
    -UserId $Utilizador `
    -LogonType Interactive `
    -RunLevel Highest

$Configuracao = New-ScheduledTaskSettingsSet `
    -StartWhenAvailable `
    -MultipleInstances IgnoreNew `
    -ExecutionTimeLimit (
        New-TimeSpan -Hours 4
    )

function Criar-Tarefa {

    param(

        [string]$Nome,

        [string]$Script,

        [string]$Parametros,

        $Trigger

    )

    $Argumentos = (
        "-NoProfile -NonInteractive " +
        "-File `"$Script`" $Parametros"
    )

    $Acao = New-ScheduledTaskAction `
        -Execute "powershell.exe" `
        -Argument $Argumentos

    Register-ScheduledTask `
        -TaskName $Nome `
        -Action $Acao `
        -Trigger $Trigger `
        -Principal $Principal `
        -Settings $Configuracao

}

$Diario = New-ScheduledTaskTrigger `
    -Daily `
    -At 10pm

Criar-Tarefa `
    "ASBD-Clinica-Backup-Diario" `
    $ScriptBackup `
    "-Tipo daily" `
    $Diario


$Semanal = New-ScheduledTaskTrigger `
    -Weekly `
    -DaysOfWeek Sunday `
    -At 11pm

Criar-Tarefa `
    "ASBD-Clinica-Backup-Semanal" `
    $ScriptBackup `
    "-Tipo weekly" `
    $Semanal


$Incremental = New-ScheduledTaskTrigger `
    -Once `
    -At (Get-Date).AddMinutes(1) `
    -RepetitionInterval (
        New-TimeSpan -Minutes 15
    )

Criar-Tarefa `
    "ASBD-Clinica-BinaryLogs" `
    $ScriptBinlog `
    "" `
    $Incremental

Write-Host "Tarefas criadas."
