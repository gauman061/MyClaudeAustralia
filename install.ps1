# Installs this kit into %USERPROFILE%\.claude (Windows PowerShell 5.1 / PowerShell 7)
# Usage:  powershell -ExecutionPolicy Bypass -File .\install.ps1
# Kept ASCII-only on purpose: PowerShell 5.1 misreads BOM-less UTF-8 scripts.
$ErrorActionPreference = 'Stop'
$Src = $PSScriptRoot
$Dst = Join-Path $HOME '.claude'
$Utf8 = New-Object System.Text.UTF8Encoding($false)
$Stamp = Get-Date -Format 'yyyyMMddHHmmss'

function Backup($path) {
    if (Test-Path $path) { Copy-Item $path "$path.bak.$Stamp"; Write-Host "backup: $path" }
}

New-Item -ItemType Directory -Force -Path (Join-Path $Dst 'agents') | Out-Null

# settings.json: merge top-level keys into existing settings
$newSettings = [IO.File]::ReadAllText((Join-Path $Src 'settings.json'), $Utf8) | ConvertFrom-Json
$settingsPath = Join-Path $Dst 'settings.json'
if (Test-Path $settingsPath) {
    Backup $settingsPath
    $cur = [IO.File]::ReadAllText($settingsPath, $Utf8) | ConvertFrom-Json
    foreach ($p in $newSettings.PSObject.Properties) {
        $cur | Add-Member -NotePropertyName $p.Name -NotePropertyValue $p.Value -Force
    }
} else {
    $cur = $newSettings
}
[IO.File]::WriteAllText($settingsPath, ($cur | ConvertTo-Json -Depth 50), $Utf8)

# subagents
foreach ($f in 'search', 'grep', 'docs') {
    $target = Join-Path $Dst "agents\$f.md"
    Backup $target
    Copy-Item (Join-Path $Src "agents\$f.md") $target -Force
}

# CLAUDE.md: append once, never overwrite
$claudeMd = Join-Path $Dst 'CLAUDE.md'
$rules = [IO.File]::ReadAllText((Join-Path $Src 'CLAUDE.md'), $Utf8)
$existing = ''
if (Test-Path $claudeMd) { $existing = [IO.File]::ReadAllText($claudeMd, $Utf8) }
if ($existing -notmatch 'claude-setup:advisor-rules') {
    if ($existing) { $existing = $existing.TrimEnd() + "`r`n`r`n" }
    [IO.File]::WriteAllText($claudeMd, $existing + $rules, $Utf8)
}

Write-Host "Done. Start 'claude' and check with /advisor and /agents."
