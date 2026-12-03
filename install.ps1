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
        if ($p.Name -ne 'permissions') {
            $cur | Add-Member -NotePropertyName $p.Name -NotePropertyValue $p.Value -Force
        }
    }
    # permissions.deny: union with the existing list (never drop the user's own rules)
    if (-not $cur.PSObject.Properties['permissions']) {
        $cur | Add-Member -NotePropertyName 'permissions' -NotePropertyValue ([pscustomobject]@{})
    }
    $deny = New-Object System.Collections.Generic.List[string]
    foreach ($r in @($cur.permissions.deny) + @($newSettings.permissions.deny)) {
        if ($r -and -not $deny.Contains([string]$r)) { $deny.Add([string]$r) }
    }
    $cur.permissions | Add-Member -NotePropertyName 'deny' -NotePropertyValue ([string[]]$deny) -Force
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

# CLAUDE.md: replace only this kit's managed block (between the marker lines); leave everything else alone.
# If there is no block yet, append it. An old block without the end marker is replaced through end of file.
$claudeMd = Join-Path $Dst 'CLAUDE.md'
$rules = [IO.File]::ReadAllText((Join-Path $Src 'CLAUDE.md'), $Utf8).TrimEnd()
$mStart = '<!-- claude-setup:advisor-rules -->'
$mEnd = '<!-- /claude-setup:advisor-rules -->'
$existing = ''
if (Test-Path $claudeMd) { $existing = [IO.File]::ReadAllText($claudeMd, $Utf8) }
$i = $existing.IndexOf($mStart)
if ($i -ge 0) {
    Backup $claudeMd
    $j = $existing.IndexOf($mEnd, $i)
    if ($j -ge 0) { $after = $existing.Substring($j + $mEnd.Length) } else { $after = "`r`n" }
    $out = $existing.Substring(0, $i) + $rules + $after
} elseif ($existing.Trim()) {
    $out = $existing.TrimEnd() + "`r`n`r`n" + $rules + "`r`n"
} else {
    $out = $rules + "`r`n"
}
[IO.File]::WriteAllText($claudeMd, $out, $Utf8)

Write-Host "Done. Start 'claude' and check with /advisor and /agents."
