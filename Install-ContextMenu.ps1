[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$backupCmd = Join-Path $scriptRoot 'Backup-Folder.cmd'
$backupPs1 = Join-Path $scriptRoot 'Backup-Folder.ps1'
$icon = Join-Path $scriptRoot 'icon.ico'

if (-not (Test-Path -LiteralPath $backupCmd)) {
    throw "Nao foi encontrado Backup-Folder.cmd em $scriptRoot"
}
if (-not (Test-Path -LiteralPath $backupPs1)) {
    throw "Nao foi encontrado Backup-Folder.ps1 em $scriptRoot"
}
if (-not (Test-Path -LiteralPath $icon)) {
    throw "Nao foi encontrado icon.ico em $scriptRoot"
}

$menuKey = 'HKCU:\Software\Classes\Directory\shell\FastBackup'
$commandKey = Join-Path $menuKey 'command'

New-Item -Path $menuKey -Force | Out-Null
New-Item -Path $commandKey -Force | Out-Null

Set-ItemProperty -Path $menuKey -Name 'MUIVerb' -Value 'Backup do projeto (zip)'
Set-ItemProperty -Path $menuKey -Name 'Icon' -Value $icon
Set-ItemProperty -Path $menuKey -Name 'Position' -Value 'Top'

$powershell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$command = '"{0}" -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{1}" -Popup "%1"' -f $powershell, $backupPs1
Set-ItemProperty -Path $commandKey -Name '(default)' -Value $command

Write-Host "Menu de contexto instalado em: $menuKey"
Write-Host "No Windows 11, abra 'Mostrar mais opcoes' para ver a entrada."
