[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Path,

    [string]$BackupsDir,

    [switch]$Popup
)

$ErrorActionPreference = 'Stop'

$logDir = Join-Path $env:LOCALAPPDATA 'WindowsFastBackup'
$logFile = Join-Path $logDir 'backup.log'

function Write-Log {
    param([string]$Message)
    try {
        if (-not (Test-Path -LiteralPath $logDir)) {
            New-Item -ItemType Directory -Path $logDir -Force | Out-Null
        }
        Add-Content -LiteralPath $logFile -Value ('{0} {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Message)
    } catch {
    }
}

try {
    if (-not (Test-Path -LiteralPath $Path)) {
        throw "A pasta nao foi encontrada: $Path"
    }

    $folder = (Resolve-Path -LiteralPath $Path).ProviderPath
    if (-not (Test-Path -LiteralPath $folder -PathType Container)) {
        throw "O caminho nao e uma pasta: $folder"
    }

    $projectName = (Get-Item -LiteralPath $folder).Name
    if ([string]::IsNullOrWhiteSpace($projectName)) {
        $projectName = 'root'
    }

    if ([string]::IsNullOrWhiteSpace($BackupsDir)) {
        $targetDir = Split-Path -Parent $folder
        if ([string]::IsNullOrWhiteSpace($targetDir)) {
            throw "Nao foi possivel determinar a pasta onde salvar o backup."
        }
    } else {
        $targetDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($BackupsDir)
        if (-not (Test-Path -LiteralPath $targetDir)) {
            New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
        }
    }

    $targetFull = (Resolve-Path -LiteralPath $targetDir).ProviderPath
    $folderPrefix = $folder.TrimEnd('\') + '\'

    if ($targetFull -eq $folder -or $targetFull.StartsWith($folderPrefix, [StringComparison]::OrdinalIgnoreCase)) {
        throw "A pasta de backup nao pode ser a propria pasta ou estar dentro dela: $targetFull"
    }

    $stamp = Get-Date -Format 'yyyyMMdd_HHmm'
    $baseName = "${stamp}_${projectName}"
    $zip = Join-Path $targetFull "$baseName.zip"
    $counter = 2
    while (Test-Path -LiteralPath $zip) {
        $zip = Join-Path $targetFull "$baseName-$counter.zip"
        $counter++
    }

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::CreateFromDirectory(
        $folder,
        $zip,
        [System.IO.Compression.CompressionLevel]::Optimal,
        $true)

    if (-not (Test-Path -LiteralPath $zip)) {
        throw "O arquivo de backup nao foi criado."
    }

    Write-Log "OK: $folder -> $zip"
    Write-Output $zip
    exit 0
} catch {
    Write-Log "ERRO: $($_.Exception.Message)"
    if ($zip -and (Test-Path -LiteralPath $zip)) {
        Remove-Item -LiteralPath $zip -Force -ErrorAction SilentlyContinue
    }
    [Console]::Error.WriteLine($_.Exception.Message)
    if ($Popup) {
        try {
            Add-Type -AssemblyName System.Windows.Forms
            [System.Windows.Forms.MessageBox]::Show($_.Exception.Message, 'Backup falhou', 'OK', 'Error') | Out-Null
        } catch {
        }
    }
    exit 1
}
