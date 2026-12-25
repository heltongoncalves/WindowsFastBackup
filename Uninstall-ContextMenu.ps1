[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

$menuKey = 'HKCU:\Software\Classes\Directory\shell\FastBackup'

if (Test-Path -LiteralPath $menuKey) {
    Remove-Item -LiteralPath $menuKey -Recurse -Force
    Write-Host "Menu de contexto removido."
} else {
    Write-Host "O menu de contexto nao estava instalado."
}
