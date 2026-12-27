<#
.SYNOPSIS
    Read-only health check of the AI video production environment. Changes nothing.

.DESCRIPTION
    Runs real checks (versions and small functional tests) and prints PASS / WARN / FAIL per item.
    "Required" items must pass for the workflow to run; the rest are optional or informational.
    Exit code 1 if any required item fails, otherwise 0.

.PARAMETER ProjectRoot  Project folder. Default: the parent of the scripts folder.
.PARAMETER Json         Print the results as JSON.
.PARAMETER PassThru     Return the result objects (used by setup-video-production.ps1).
.PARAMETER Quiet        Do not print the table.

.EXAMPLE
    .\scripts\verify-environment.ps1
#>
[CmdletBinding()]
param([string]$ProjectRoot, [switch]$Json, [switch]$PassThru, [switch]$Quiet)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Continue'
$global:LASTEXITCODE = 0
if ($ProjectRoot) { $Root = [IO.Path]::GetFullPath($ProjectRoot) } else { $Root = [IO.Path]::GetFullPath((Split-Path -Parent $PSScriptRoot)) }
$Tools = Join-Path $Root '.tools'
$VenvPy = Join-Path $Root '.venv\Scripts\python.exe'
$results = New-Object System.Collections.Generic.List[object]

# process-scoped environment, the same values enable-local-tools.ps1 sets
$env:PATH = "$Tools\node;$Tools\ffmpeg\bin;$Root\.venv\Scripts;$Root\node_modules\.bin;$env:PATH"
$env:HYPERFRAMES_FFMPEG_PATH = Join-Path $Tools 'ffmpeg\bin\ffmpeg.exe'
$env:HYPERFRAMES_FFPROBE_PATH = Join-Path $Tools 'ffmpeg\bin\ffprobe.exe'
$env:HYPERFRAMES_PYTHON = $VenvPy
$env:XDG_CACHE_HOME = Join-Path $Tools 'cache'

function Run {
    param([string]$FilePath, [string[]]$Arguments = @(), [string]$Cwd = $Root)
    $old = (Get-Location).Path; $out = @(); $code = 0
    try { Set-Location -LiteralPath $Cwd; $global:LASTEXITCODE = 0; $out = @(& $FilePath @Arguments 2>&1 | ForEach-Object { "$_" }); $code = $global:LASTEXITCODE }
    catch { $out = @($_.Exception.Message); $code = 1 }
    finally { Set-Location -LiteralPath $old }
    [pscustomobject]@{ Code = $code; Text = ($out -join "`n") }
}

function Check {
    # The scriptblock returns a detail string (PASS), or throws (FAIL / WARN when not required).
    param([string]$Name, [bool]$Required, [scriptblock]$Test)
    try { $detail = [string](& $Test); $status = 'PASS' }
    catch { $detail = $_.Exception.Message; $status = if ($Required) { 'FAIL' } else { 'WARN' } }
    $results.Add([pscustomobject]@{ Name = $Name; Required = $Required; Status = $status; Detail = $detail })
}

# ---- system
Check 'PowerShell 5.1 or newer' $true { if ($PSVersionTable.PSVersion -lt [version]'5.1') { throw "version $($PSVersionTable.PSVersion)" }; "$($PSVersionTable.PSVersion)" }
Check 'Windows 10 1809+ / 64-bit' $true { $os = Get-CimInstance Win32_OperatingSystem; if ([int]$os.BuildNumber -lt 17763 -or -not [Environment]::Is64BitOperatingSystem) { throw "$($os.Caption) build $($os.BuildNumber)" }; "$($os.Caption) build $($os.BuildNumber)" }
Check 'Disk space (at least 10 GB free)' $false { $d = Get-PSDrive -Name (Split-Path -Qualifier $Root).TrimEnd(':'); $g = [math]::Round($d.Free / 1GB, 1); if ($g -lt 10) { throw "$g GB free" }; "$g GB free" }
Check 'Free memory (rendering wants about 2 GB)' $false { $m = [math]::Round((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB, 1); if ($m -lt 2) { throw "$m GB free: close other apps before rendering" }; "$m GB free" }

# ---- project
Check 'Project folders' $true {
    $need = 'raw', 'references', 'brand-kit', 'assets', 'skills', 'projects', 'exports', 'tools', 'scripts', 'prompts', 'documentation'
    $miss = @($need | Where-Object { -not (Test-Path -LiteralPath (Join-Path $Root $_)) })
    if ($miss.Count) { throw ('missing: ' + ($miss -join ', ')) }; "$($need.Count) present"
}
Check 'Project files (activate, requirements, package.json, tools)' $true {
    $need = 'enable-local-tools.ps1', 'requirements.txt', 'package.json', 'tools\sfx.py', 'tools\export_formats.py', 'tools\cut_shorts.py', 'CLAUDE.md'
    $miss = @($need | Where-Object { -not (Test-Path -LiteralPath (Join-Path $Root $_)) })
    if ($miss.Count) { throw ('missing: ' + ($miss -join ', ')) }; "$($need.Count) present"
}

# ---- tools
Check 'Node.js 22+ (portable, .tools\node)' $true { $e = Join-Path $Tools 'node\node.exe'; if (-not (Test-Path $e)) { throw 'not installed' }; $v = (Run $e @('--version')).Text.Trim(); if (-not ($v -match '^v(\d+)\.') -or [int]$Matches[1] -lt 22) { throw "found $v, need 22 or newer" }; $v }
Check 'npm (portable)' $true { $e = Join-Path $Tools 'node\npm.cmd'; if (-not (Test-Path $e)) { throw 'not installed' }; (Run $e @('--version')).Text.Trim() }
Check 'FFmpeg (portable) and a real encode test' $true {
    $e = Join-Path $Tools 'ffmpeg\bin\ffmpeg.exe'; if (-not (Test-Path $e)) { throw 'not installed' }
    $v = ((Run $e @('-version')).Text -split "`n")[0] -replace ' Copyright.*', ''
    $r = Run $e @('-hide_banner', '-loglevel', 'error', '-f', 'lavfi', '-i', 'testsrc=size=320x240:rate=24:duration=0.5', '-c:v', 'libx264', '-f', 'null', '-')
    if ($r.Code -ne 0) { throw "encode test failed: $($r.Text)" }; $v
}
Check 'FFprobe (portable)' $true { $e = Join-Path $Tools 'ffmpeg\bin\ffprobe.exe'; if (-not (Test-Path $e)) { throw 'not installed' }; ((Run $e @('-version')).Text -split "`n")[0] -replace ' Copyright.*', '' }
Check 'Python venv (.venv)' $true { if (-not (Test-Path $VenvPy)) { throw 'not created' }; (Run $VenvPy @('--version')).Text.Trim() }
foreach ($pkg in 'openai-whisper', 'yt-dlp', 'kokoro-onnx', 'soundfile', 'earshot', 'torch') {
    $p = $pkg
    Check "Python package: $p" $true {
        if (-not (Test-Path $VenvPy)) { throw 'venv missing' }
        $r = Run $VenvPy @('-m', 'pip', 'show', $p)
        if ($r.Code -ne 0) { throw 'not installed' }
        ($r.Text -split "`n" | Where-Object { $_ -match '^Version:' } | Select-Object -First 1).Trim()
    }
}
Check 'Whisper imports and loads' $true { $r = Run $VenvPy @('-c', "import whisper; print('whisper OK')"); if ($r.Code -ne 0) { throw ($r.Text -split "`n" | Select-Object -Last 1) }; $r.Text.Trim() }
Check 'HyperFrames CLI' $true { $e = Join-Path $Tools 'node\npx.cmd'; $r = Run $e @('hyperframes', '--version'); if ($r.Code -ne 0) { throw 'not installed (run setup)' }; ($r.Text -split "`n" | Select-Object -Last 1).Trim() }
Check 'HyperFrames doctor: FFmpeg, FFprobe, Chrome' $true {
    $r = Run (Join-Path $Tools 'node\npx.cmd') @('hyperframes', 'doctor', '--json')
    $i = $r.Text.IndexOf('{'); $k = $r.Text.LastIndexOf('}'); if ($i -lt 0 -or $k -le $i) { throw 'doctor gave no JSON' }
    $doc = $r.Text.Substring($i, $k - $i + 1) | ConvertFrom-Json
    $bad = @($doc.checks | Where-Object { $_.name -in 'FFmpeg', 'FFprobe', 'Chrome', 'Node.js' -and -not $_.ok } | ForEach-Object { $_.name })
    if ($bad.Count) { throw ('not ok: ' + ($bad -join ', ')) }; 'all ok'
}
Check 'OpenFilm (timeline editor)' $true { $r = Run (Join-Path $Tools 'node\node.exe') @((Join-Path $Root 'node_modules\openfilm\bin\openfilm.mjs'), '--version'); if ($r.Code -ne 0) { throw 'not installed (run setup)' }; ($r.Text -split "`n" | Select-Object -Last 1).Trim() }
Check 'enable-local-tools.ps1 loads in a clean PowerShell' $true {
    $ps = (Get-Command powershell.exe -ErrorAction Stop).Source
    $r = Run $ps @('-NoProfile', '-Command', ". '$Root\enable-local-tools.ps1' | Out-Null; ffmpeg -version | Select-Object -First 1; node --version")
    if ($r.Code -ne 0 -or $r.Text -notmatch 'ffmpeg version') { throw $r.Text }; 'ok'
}

# ---- skills
Check 'Project skills (SKILL.md present and linked)' $true {
    $dirs = @(Get-ChildItem -LiteralPath (Join-Path $Root 'skills') -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') })
    if ($dirs.Count -eq 0) { throw 'no skills found' }
    $unlinked = @($dirs | Where-Object { -not (Test-Path -LiteralPath (Join-Path $Root ".claude\skills\$($_.Name)\SKILL.md")) } | ForEach-Object { $_.Name })
    if ($unlinked.Count) { throw ('not linked into .claude\skills: ' + ($unlinked -join ', ') + ' (run setup)') }
    "$($dirs.Count) skills linked"
}

# ---- optional / informational
Check 'System Python 3.10-3.13 (only needed to create the venv)' $false { $r = Run 'python' @('--version'); if ($r.Code -ne 0) { throw 'not on PATH' }; $r.Text.Trim() }
Check 'Git' $false { $r = Run 'git' @('--version'); if ($r.Code -ne 0) { throw 'not installed (optional)' }; $r.Text.Trim() }
Check 'Claude Code (CLI or desktop app)' $false {
    $c = Get-Command claude -ErrorAction SilentlyContinue
    if ($c) { return ((Run $c.Source @('--version')).Text.Trim()) }
    $a = $null; try { $a = Get-AppxPackage -Name 'Claude' -ErrorAction SilentlyContinue | Select-Object -First 1 } catch { }
    if ($a) { return "Claude desktop app $($a.Version)" }
    throw 'not found (install the desktop app or the CLI)'
}
Check 'HyperFrames user-level skills' $false { if (-not (Test-Path (Join-Path $env:USERPROFILE '.claude\skills\hyperframes'))) { throw 'not installed: run "npx hyperframes skills update" (optional)' }; 'present' }
Check 'Whisper "small" model cached' $false { $m = Get-ChildItem -Path (Join-Path $Tools 'cache\whisper') -Filter 'small.pt' -ErrorAction SilentlyContinue; if (-not $m) { throw 'will download on first use (about 460 MB)' }; 'cached' }
Check 'Kokoro voice model cached' $false { $m = Get-ChildItem -Path (Join-Path $Tools 'cache\hyperframes\tts') -Recurse -Filter '*.onnx' -ErrorAction SilentlyContinue; if (-not $m) { throw 'will download on first use of speak (about 340 MB)' }; 'cached' }

# ---- output
$fail = @($results | Where-Object { $_.Required -and $_.Status -eq 'FAIL' }).Count
$warn = @($results | Where-Object { $_.Status -eq 'WARN' }).Count
if ($Json) { $results | ConvertTo-Json -Depth 3 }
elseif (-not $Quiet) {
    $results | Format-Table @{ n = 'Status'; e = { $_.Status } }, @{ n = 'Req'; e = { if ($_.Required) { 'yes' } else { 'no' } } }, Name, Detail -AutoSize -Wrap
    $color = if ($fail -gt 0) { 'Red' } elseif ($warn -gt 0) { 'Yellow' } else { 'Green' }
    Write-Host ("{0} checks | {1} required failures | {2} warnings" -f $results.Count, $fail, $warn) -ForegroundColor $color
}
if ($PassThru) { $results; return }
if ($fail -gt 0) { exit 1 } else { exit 0 }
