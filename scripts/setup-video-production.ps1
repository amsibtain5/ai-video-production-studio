<#
.SYNOPSIS
    Sets up the AI video production environment on a Windows machine. Safe to run repeatedly.

.DESCRIPTION
    Everything is installed INSIDE the project folder (portable Node.js, FFmpeg, a Python venv with
    Whisper / yt-dlp / the local AI voice, HyperFrames from npm). Nothing is installed globally unless you
    pass -InstallPython, -InstallGit or -InstallClaudeCode (these use winget).

    The script only creates what is missing. It never overwrites an existing file, never deletes anything,
    and never touches raw/, exports/ or projects/. Steps that need you (signing in to Claude Code,
    optional HeyGen sign-in) are listed in the report as MANUAL instead of being pretended done.

.PARAMETER ProjectRoot     Project folder. Default: the parent of the scripts folder.
.PARAMETER DryRun          Show what would be done. Changes nothing, writes no files.
.PARAMETER InstallPython   If no Python 3.10-3.13 is found, install Python 3.13 with winget (user scope).
.PARAMETER InstallGit      If Git is missing, install Git for Windows with winget.
.PARAMETER InstallClaudeCode  If the claude CLI is missing, install it with winget (Anthropic.ClaudeCode).
.PARAMETER InitGit         Run "git init" and add a .gitignore (only if the folder is not a repository yet).
.PARAMETER PrefetchModels  Download the Whisper "small" model and the Kokoro voice model now (about 1 GB).
.PARAMETER SkipVerify      Do not run verify-environment.ps1 at the end.

.EXAMPLE
    Set-ExecutionPolicy -Scope Process Bypass
    .\scripts\setup-video-production.ps1

.EXAMPLE
    .\scripts\setup-video-production.ps1 -DryRun
    .\scripts\setup-video-production.ps1 -ProjectRoot D:\VideoProduction -InstallPython -InstallGit -PrefetchModels
#>
[CmdletBinding()]
param(
    [string]$ProjectRoot,
    [switch]$DryRun,
    [switch]$InstallPython,
    [switch]$InstallGit,
    [switch]$InstallClaudeCode,
    [switch]$InitGit,
    [switch]$PrefetchModels,
    [switch]$SkipVerify
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Continue'
$global:LASTEXITCODE = 0
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }

$script:IsDryRun = [bool]$DryRun
$script:Results = New-Object System.Collections.Generic.List[object]
$script:LogFile = $null
$script:Started = Get-Date

# ---------------------------------------------------------------- logging and result helpers
function Write-Log {
    param([string]$Message, [string]$Level = 'INFO')
    $color = switch ($Level) { 'ERROR' { 'Red' } 'WARN' { 'Yellow' } 'OK' { 'Green' } 'DRY' { 'Cyan' } 'STEP' { 'White' } default { 'Gray' } }
    Write-Host ("[{0}] {1}" -f $Level, $Message) -ForegroundColor $color
    Add-LogLine ("{0} [{1}] {2}" -f (Get-Date -Format 'HH:mm:ss'), $Level, $Message)
}

function Add-LogLine {
    param([string]$Line)
    if ($script:LogFile) { try { Add-Content -LiteralPath $script:LogFile -Value $Line -Encoding UTF8 } catch { } }
}

function Add-Result {
    # Status: OK | INSTALLED | SKIPPED | FAILED | MANUAL | DRYRUN
    param([string]$Step, [string]$Item, [string]$Status, [string]$Detail = '')
    $script:Results.Add([pscustomobject]@{ Step = $Step; Item = $Item; Status = $Status; Detail = $Detail })
    $level = switch ($Status) { 'FAILED' { 'ERROR' } 'MANUAL' { 'WARN' } 'DRYRUN' { 'DRY' } default { 'OK' } }
    Write-Log ("{0}: {1} -> {2} {3}" -f $Step, $Item, $Status, $Detail) $level
}

function Invoke-Action {
    # Runs a change only when not in dry-run mode. Returns $true on success.
    param([string]$Description, [scriptblock]$Action)
    if ($script:IsDryRun) { Write-Log "Would: $Description" 'DRY'; return $true }
    Write-Log $Description 'STEP'
    try { $null = & $Action; return $true }
    catch { Write-Log ("FAILED: {0} -- {1}" -f $Description, $_.Exception.Message) 'ERROR'; return $false }
}

function Invoke-Native {
    # Runs an external program, logs its output, returns ExitCode and Output.
    param([string]$FilePath, [string[]]$Arguments = @(), [string]$WorkingDirectory)
    $old = (Get-Location).Path
    $out = @(); $code = 0
    try {
        if ($WorkingDirectory) { Set-Location -LiteralPath $WorkingDirectory }
        $global:LASTEXITCODE = 0
        $out = @(& $FilePath @Arguments 2>&1 | ForEach-Object { "$_" })
        $code = $global:LASTEXITCODE
    } catch { $out = @($_.Exception.Message); $code = 1 }
    finally { Set-Location -LiteralPath $old }
    foreach ($l in $out) { Add-LogLine ("    " + $l) }
    return [pscustomobject]@{ ExitCode = $code; Output = ($out -join "`n") }
}

function Get-Download {
    param([string]$Url, [string]$Destination)
    Invoke-WebRequest -Uri $Url -OutFile $Destination -UseBasicParsing
}

# ---------------------------------------------------------------- preflight
function Test-Preflight {
    Write-Log 'Preflight checks' 'STEP'
    $psv = $PSVersionTable.PSVersion
    if ($psv.Major -lt 5 -or ($psv.Major -eq 5 -and $psv.Minor -lt 1)) { Add-Result 'Preflight' 'PowerShell' 'FAILED' "version $psv (need 5.1 or newer)"; return $false }
    Add-Result 'Preflight' 'PowerShell' 'OK' "version $psv"

    $os = Get-CimInstance Win32_OperatingSystem
    $build = [int]$os.BuildNumber
    if ($build -lt 17763) { Add-Result 'Preflight' 'Windows version' 'FAILED' "build $build (need Windows 10 1809 / build 17763 or newer)"; return $false }
    Add-Result 'Preflight' 'Windows version' 'OK' ("{0} build {1}" -f $os.Caption, $build)

    $arch = $env:PROCESSOR_ARCHITECTURE
    if ($arch -notin @('AMD64', 'ARM64')) { Add-Result 'Preflight' 'Architecture' 'FAILED' "$arch is not supported (need 64-bit)"; return $false }
    $detail = $arch
    if ($arch -eq 'ARM64') { $detail = 'ARM64 (the FFmpeg build is x64 and runs through emulation)' }
    Add-Result 'Preflight' 'Architecture' 'OK' $detail

    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    $isAdmin = ([Security.Principal.WindowsPrincipal]::new($id)).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    Add-Result 'Preflight' 'Permissions' 'OK' $(if ($isAdmin) { 'running as administrator (not required)' } else { 'standard user (enough: everything installs inside the project folder)' })

    $freeGb = [math]::Round((Get-PSDrive -Name (Split-Path -Qualifier $script:Root).TrimEnd(':')).Free / 1GB, 1)
    if ($freeGb -lt 10) { Add-Result 'Preflight' 'Disk space' 'MANUAL' "$freeGb GB free; about 6 GB are needed for the tools and models" }
    else { Add-Result 'Preflight' 'Disk space' 'OK' "$freeGb GB free" }
    return $true
}

function Resolve-Root {
    if ($ProjectRoot) { $p = $ProjectRoot } else { $p = Split-Path -Parent $PSScriptRoot }
    $full = [IO.Path]::GetFullPath($p)
    if (-not (Test-Path -LiteralPath $full) -and -not $script:IsDryRun) { New-Item -ItemType Directory -Force -Path $full | Out-Null }
    return $full
}

# ---------------------------------------------------------------- environment for child processes (process scope only)
function Enter-ProjectEnvironment {
    $env:PATH = "$($script:Tools)\node;$($script:Tools)\ffmpeg\bin;$($script:Root)\.venv\Scripts;$($script:Root)\node_modules\.bin;$env:PATH"
    $env:VIRTUAL_ENV = Join-Path $script:Root '.venv'
    $env:HYPERFRAMES_FFMPEG_PATH = Join-Path $script:Tools 'ffmpeg\bin\ffmpeg.exe'
    $env:HYPERFRAMES_FFPROBE_PATH = Join-Path $script:Tools 'ffmpeg\bin\ffprobe.exe'
    $env:HYPERFRAMES_PYTHON = Join-Path $script:Root '.venv\Scripts\python.exe'
    $env:XDG_CACHE_HOME = Join-Path $script:Tools 'cache'
}

# ---------------------------------------------------------------- steps
function Initialize-Directories {
    $dirs = @('raw', 'references', 'references\flow-prompts', 'inspirations', 'brand-kit', 'assets\music', 'assets\sfx', 'assets\images',
        'assets\fonts', 'skills', 'projects', 'exports', 'b-rolls', 'transcripts', 'tools', 'documentation', 'scripts', 'prompts',
        'templates', 'logs', 'logs\backups', '.claude\skills', '.tools')
    $created = 0
    foreach ($d in $dirs) {
        $p = Join-Path $script:Root $d
        if (Test-Path -LiteralPath $p) { continue }
        if (Invoke-Action "Create folder $d" { New-Item -ItemType Directory -Force -Path $p | Out-Null }) { $created++ }
    }
    if ($created -eq 0) { Add-Result 'Folders' 'project structure' 'OK' 'all folders already exist' }
    elseif ($script:IsDryRun) { Add-Result 'Folders' 'project structure' 'DRYRUN' "$created folder(s) would be created" }
    else { Add-Result 'Folders' 'project structure' 'INSTALLED' "$created folder(s) created" }
}

function Initialize-Log {
    if ($script:IsDryRun) { return }
    $logDir = Join-Path $script:Root 'logs'
    New-Item -ItemType Directory -Force -Path $logDir | Out-Null
    $script:LogFile = Join-Path $logDir ("setup-{0}.log" -f $script:Started.ToString('yyyyMMdd-HHmmss'))
    Add-Content -LiteralPath $script:LogFile -Value ("Setup started {0} | root {1}" -f $script:Started, $script:Root) -Encoding UTF8
}

function Find-SystemPython {
    # Returns the path of a working Python 3.10 - 3.13, or $null.
    $candidates = New-Object System.Collections.Generic.List[string]
    # skip the Microsoft Store stub and any Python that lives inside a virtual environment (including this project's .venv)
    foreach ($c in @(Get-Command python -All -ErrorAction SilentlyContinue)) { if ($c.Source -and $c.Source -notmatch 'WindowsApps' -and $c.Source -notmatch '\\\.?venv\\') { $candidates.Add($c.Source) } }
    foreach ($ver in '3.13', '3.12', '3.11', '3.10') {
        $py = Get-Command py -ErrorAction SilentlyContinue
        if ($py) { $r = Invoke-Native $py.Source @("-$ver", '-c', 'import sys; print(sys.executable)'); if ($r.ExitCode -eq 0 -and (Test-Path -LiteralPath $r.Output.Trim())) { $candidates.Add($r.Output.Trim()) } }
    }
    foreach ($c in $candidates) {
        $r = Invoke-Native $c @('-c', "import sys; print('%d.%d' % sys.version_info[:2])")
        if ($r.ExitCode -eq 0 -and $r.Output.Trim() -match '^3\.(\d+)$' -and [int]$Matches[1] -ge 10 -and [int]$Matches[1] -le 13) { return $c }
    }
    return $null
}

function Install-WithWinget {
    param([string]$Id, [string]$Name, [string[]]$Extra = @())
    $winget = Get-Command winget -ErrorAction SilentlyContinue
    if (-not $winget) { Add-Result 'Prerequisites' $Name 'MANUAL' "winget not found; install $Name manually"; return $false }
    $wingetArgs = @('install', '--id', $Id, '--exact', '--accept-package-agreements', '--accept-source-agreements') + $Extra
    $null = Invoke-Action "winget install $Id" {
        $r = Invoke-Native $winget.Source $wingetArgs
        if ($r.ExitCode -ne 0) { throw "winget exit code $($r.ExitCode)" }
        $script:wingetOk = $true
    }
    if ($script:IsDryRun) { return $false }
    return [bool](Get-Variable -Name wingetOk -Scope Script -ErrorAction SilentlyContinue -ValueOnly)
}

function Install-Prerequisites {
    # Python (needed once to create the venv)
    $script:SysPython = Find-SystemPython
    if ($script:SysPython) { Add-Result 'Prerequisites' 'Python 3.10-3.13' 'OK' $script:SysPython }
    elseif ($InstallPython) {
        $script:wingetOk = $false
        if (Install-WithWinget 'Python.Python.3.13' 'Python 3.13' @('--scope', 'user')) { $script:SysPython = Find-SystemPython }
        if ($script:SysPython) { Add-Result 'Prerequisites' 'Python 3.13' 'INSTALLED' $script:SysPython }
        elseif ($script:IsDryRun) { Add-Result 'Prerequisites' 'Python 3.13' 'DRYRUN' 'would be installed with winget' }
        else { Add-Result 'Prerequisites' 'Python 3.13' 'MANUAL' 'installed but not found yet: open a NEW terminal and re-run this script' }
    }
    else { Add-Result 'Prerequisites' 'Python 3.10-3.13' 'MANUAL' 'not found. Re-run with -InstallPython, or install it from https://www.python.org/downloads/ (tick "Add python.exe to PATH")' }

    # Git (optional)
    $git = Get-Command git -ErrorAction SilentlyContinue
    if ($git) { Add-Result 'Prerequisites' 'Git (optional)' 'OK' ((Invoke-Native $git.Source @('--version')).Output.Trim()) }
    elseif ($InstallGit) { $script:wingetOk = $false; if (Install-WithWinget 'Git.Git' 'Git') { Add-Result 'Prerequisites' 'Git' 'INSTALLED' 'open a new terminal to use it' } elseif ($script:IsDryRun) { Add-Result 'Prerequisites' 'Git' 'DRYRUN' 'would be installed with winget' } }
    else { Add-Result 'Prerequisites' 'Git (optional)' 'SKIPPED' 'not installed (only needed for version control; use -InstallGit)' }
}

function Install-LocalNode {
    $exe = Join-Path $script:Tools 'node\node.exe'
    if (Test-Path -LiteralPath $exe) {
        $v = (Invoke-Native $exe @('--version')).Output.Trim()
        if ($v -match '^v(\d+)\.' -and [int]$Matches[1] -ge 22) { Add-Result 'Node.js' 'portable (local)' 'OK' $v; return }
    }
    $suffix = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'win-arm64' } else { 'win-x64' }
    $ok = Invoke-Action "Download and verify portable Node.js 24 ($suffix) into .tools\node" {
        New-Item -ItemType Directory -Force -Path $script:Tools | Out-Null
        $sums = (Invoke-WebRequest -Uri 'https://nodejs.org/dist/latest-v24.x/SHASUMS256.txt' -UseBasicParsing).Content
        $line = ($sums -split "`n" | Where-Object { $_ -match "$suffix\.zip$" } | Select-Object -First 1)
        if (-not $line) { throw 'could not find the Node.js zip in SHASUMS256.txt' }
        $hash, $file = $line.Trim() -split '\s+'
        $zip = Join-Path $script:Tools $file
        Get-Download "https://nodejs.org/dist/latest-v24.x/$file" $zip
        if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLower() -ne $hash.ToLower()) { Remove-Item -LiteralPath $zip -Force; throw 'Node.js checksum mismatch' }
        $tmp = Join-Path $script:Tools '_node_extract'
        if (Test-Path $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force }
        Expand-Archive -LiteralPath $zip -DestinationPath $tmp -Force
        $inner = Get-ChildItem -LiteralPath $tmp -Directory | Select-Object -First 1
        $dest = Join-Path $script:Tools 'node'
        if (Test-Path $dest) { Remove-Item -LiteralPath $dest -Recurse -Force }
        Move-Item -LiteralPath $inner.FullName -Destination $dest
        Remove-Item -LiteralPath $tmp -Recurse -Force
        Remove-Item -LiteralPath $zip -Force
    }
    if ($script:IsDryRun) { Add-Result 'Node.js' 'portable (local)' 'DRYRUN' 'would be downloaded' }
    elseif ($ok -and (Test-Path -LiteralPath $exe)) { Add-Result 'Node.js' 'portable (local)' 'INSTALLED' ((Invoke-Native $exe @('--version')).Output.Trim()) }
    else { Add-Result 'Node.js' 'portable (local)' 'FAILED' 'see the log file' }
}

function Install-LocalFFmpeg {
    $exe = Join-Path $script:Tools 'ffmpeg\bin\ffmpeg.exe'
    if ((Test-Path -LiteralPath $exe) -and (Test-Path -LiteralPath (Join-Path $script:Tools 'ffmpeg\bin\ffprobe.exe'))) {
        $v = ((Invoke-Native $exe @('-version')).Output -split "`n")[0] -replace ' Copyright.*', ''
        Add-Result 'FFmpeg' 'portable (local)' 'OK' $v; return
    }
    $ok = Invoke-Action 'Download and verify FFmpeg (gyan.dev release essentials) into .tools\ffmpeg' {
        New-Item -ItemType Directory -Force -Path $script:Tools | Out-Null
        $url = 'https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip'
        $zip = Join-Path $script:Tools 'ffmpeg.zip'
        Get-Download $url $zip
        $expected = ((Invoke-WebRequest -Uri "$url.sha256" -UseBasicParsing).Content).Trim().ToLower()
        if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLower() -ne $expected) { Remove-Item -LiteralPath $zip -Force; throw 'FFmpeg checksum mismatch' }
        $tmp = Join-Path $script:Tools '_ffmpeg_extract'
        if (Test-Path $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force }
        Expand-Archive -LiteralPath $zip -DestinationPath $tmp -Force
        $inner = Get-ChildItem -LiteralPath $tmp -Directory | Select-Object -First 1
        $dest = Join-Path $script:Tools 'ffmpeg'
        if (Test-Path $dest) { Remove-Item -LiteralPath $dest -Recurse -Force }
        Move-Item -LiteralPath $inner.FullName -Destination $dest
        Remove-Item -LiteralPath $tmp -Recurse -Force
        Remove-Item -LiteralPath $zip -Force
    }
    if ($script:IsDryRun) { Add-Result 'FFmpeg' 'portable (local)' 'DRYRUN' 'would be downloaded' }
    elseif ($ok -and (Test-Path -LiteralPath $exe)) { Add-Result 'FFmpeg' 'portable (local)' 'INSTALLED' ((((Invoke-Native $exe @('-version')).Output -split "`n")[0]) -replace ' Copyright.*', '') }
    else { Add-Result 'FFmpeg' 'portable (local)' 'FAILED' 'see the log file' }
}

function Install-NpmPackages {
    $hf = Join-Path $script:Root 'node_modules\hyperframes\package.json'
    $of = Join-Path $script:Root 'node_modules\openfilm\package.json'
    if ((Test-Path -LiteralPath $hf) -and (Test-Path -LiteralPath $of)) { Add-Result 'OpenFilm' 'npm package' 'OK' ('version ' + (Get-Content -LiteralPath $of -Raw | ConvertFrom-Json).version); Add-Result 'HyperFrames' 'npm package' 'OK' ('version ' + (Get-Content -LiteralPath $hf -Raw | ConvertFrom-Json).version); return }
    $npm = Join-Path $script:Tools 'node\npm.cmd'
    if (-not (Test-Path -LiteralPath $npm)) { Add-Result 'HyperFrames' 'npm package' $(if ($script:IsDryRun) { 'DRYRUN' } else { 'FAILED' }) 'local Node.js is not available yet'; return }
    $pkg = Join-Path $script:Root 'package.json'
    $ok = Invoke-Action 'npm install (HyperFrames, OpenFilm) in the project folder' {
        if (-not (Test-Path -LiteralPath $pkg)) { [IO.File]::WriteAllText($pkg, '{"name":"video-production","private":true,"version":"1.0.0","engines":{"node":">=22"}}', (New-Object Text.UTF8Encoding $false)) }
        $deps = (Get-Content -LiteralPath $pkg -Raw | ConvertFrom-Json)
        $hasDep = ($deps.PSObject.Properties.Name -contains 'dependencies') -and ($deps.dependencies.PSObject.Properties.Name -contains 'hyperframes') -and ($deps.dependencies.PSObject.Properties.Name -contains 'openfilm')
        $npmArgs = if ($hasDep) { @('install', '--no-audit', '--no-fund') } else { @('install', 'hyperframes', 'openfilm@0.5.8', '--no-audit', '--no-fund') }
        $r = Invoke-Native $npm $npmArgs $script:Root
        if ($r.ExitCode -ne 0) { throw "npm exit code $($r.ExitCode)" }
    }
    if (-not $script:IsDryRun) { if ($ok -and (Test-Path -LiteralPath $of)) { Add-Result 'OpenFilm' 'npm package' 'INSTALLED' 'its browser (about 120 MB) downloads on first use' } else { Add-Result 'OpenFilm' 'npm package' 'FAILED' 'see the log file' } }
    if ($script:IsDryRun) { Add-Result 'HyperFrames' 'npm package' 'DRYRUN' 'would be installed' }
    elseif ($ok -and (Test-Path -LiteralPath $hf)) { Add-Result 'HyperFrames' 'npm package' 'INSTALLED' ('version ' + (Get-Content -LiteralPath $hf -Raw | ConvertFrom-Json).version) }
    else { Add-Result 'HyperFrames' 'npm package' 'FAILED' 'see the log file' }
}

function Test-PipPackage {
    param([string]$VenvPython, [string]$Name)
    $r = Invoke-Native $VenvPython @('-m', 'pip', 'show', $Name)
    return ($r.ExitCode -eq 0)
}

function Install-PythonEnvironment {
    $venvPy = Join-Path $script:Root '.venv\Scripts\python.exe'
    if (-not (Test-Path -LiteralPath $venvPy)) {
        if (-not $script:SysPython) { Add-Result 'Python venv' '.venv' 'MANUAL' 'no system Python available to create it (see Prerequisites)'; return }
        $null = Invoke-Action 'Create the Python virtual environment (.venv)' {
            $r = Invoke-Native $script:SysPython @('-m', 'venv', (Join-Path $script:Root '.venv'))
            if ($r.ExitCode -ne 0) { throw "venv creation failed (exit code $($r.ExitCode))" }
        }
        if ($script:IsDryRun) { Add-Result 'Python venv' '.venv' 'DRYRUN' 'would be created; packages would then be installed'; return }
        if (-not (Test-Path -LiteralPath $venvPy)) { Add-Result 'Python venv' '.venv' 'FAILED' 'see the log file'; return }
        Add-Result 'Python venv' '.venv' 'INSTALLED' ((Invoke-Native $venvPy @('--version')).Output.Trim())
    }
    else { Add-Result 'Python venv' '.venv' 'OK' ((Invoke-Native $venvPy @('--version')).Output.Trim()) }

    $required = @('openai-whisper', 'yt-dlp', 'kokoro-onnx', 'soundfile', 'earshot', 'torch')
    $missing = @($required | Where-Object { -not (Test-PipPackage $venvPy $_) })
    if ($missing.Count -eq 0) { Add-Result 'Python packages' ($required -join ', ') 'OK' 'all installed'; return }

    $null = Invoke-Action ("Install missing Python packages: " + ($missing -join ', ')) {
        $null = Invoke-Native $venvPy @('-m', 'pip', 'install', '--quiet', '--upgrade', 'pip')
        if ($missing -contains 'torch') {
            $r = Invoke-Native $venvPy @('-m', 'pip', 'install', '--quiet', 'torch', '--index-url', 'https://download.pytorch.org/whl/cpu')
            if ($r.ExitCode -ne 0) { throw "torch (CPU) install failed (exit code $($r.ExitCode))" }
        }
        $req = Join-Path $script:Root 'requirements.txt'
        if (-not (Test-Path -LiteralPath $req)) {
            [IO.File]::WriteAllText($req, ("openai-whisper==20250625`r`nyt-dlp[default]==2026.10.26`r`nkokoro-onnx==0.6.1`r`nsoundfile==0.14.0`r`nearshot @ https://github.com/Leonxlnx/earshot/archive/613c86743cc912c1dbbbf7a8c54ac472184b5b05.zip`r`n"), (New-Object Text.UTF8Encoding $false))
        }
        $r = Invoke-Native $venvPy @('-m', 'pip', 'install', '--quiet', '-r', $req)
        if ($r.ExitCode -ne 0) { throw "pip install -r requirements.txt failed (exit code $($r.ExitCode))" }
    }
    if ($script:IsDryRun) { Add-Result 'Python packages' ($missing -join ', ') 'DRYRUN' 'would be installed'; return }
    $still = @($required | Where-Object { -not (Test-PipPackage $venvPy $_) })
    if ($still.Count -eq 0) { Add-Result 'Python packages' ($missing -join ', ') 'INSTALLED' 'ok' } else { Add-Result 'Python packages' ($still -join ', ') 'FAILED' 'still missing; see the log file' }
}

function Install-HyperFramesBrowser {
    $npx = Join-Path $script:Tools 'node\npx.cmd'
    if (-not (Test-Path -LiteralPath (Join-Path $script:Root 'node_modules\hyperframes')) -or -not (Test-Path -LiteralPath $npx)) {
        Add-Result 'HyperFrames' 'Chrome for rendering' $(if ($script:IsDryRun) { 'DRYRUN' } else { 'SKIPPED' }) 'HyperFrames is not installed yet'; return
    }
    $r = Invoke-Native $npx @('hyperframes', 'doctor', '--json') $script:Root
    $chromeOk = $false
    try {
        $txt = $r.Output; $i = $txt.IndexOf('{'); $k = $txt.LastIndexOf('}')
        if ($i -ge 0 -and $k -gt $i) { $doc = $txt.Substring($i, $k - $i + 1) | ConvertFrom-Json; $chromeOk = [bool](($doc.checks | Where-Object { $_.name -eq 'Chrome' }).ok) }
    } catch { }
    if ($chromeOk) { Add-Result 'HyperFrames' 'Chrome for rendering' 'OK' 'found'; return }
    $ok = Invoke-Action 'Download Chrome for HyperFrames rendering (hyperframes browser ensure, about 150 MB, stored in your user cache)' {
        $r2 = Invoke-Native $npx @('hyperframes', 'browser', 'ensure') $script:Root
        if ($r2.ExitCode -ne 0) { throw "browser ensure exit code $($r2.ExitCode)" }
    }
    if ($script:IsDryRun) { Add-Result 'HyperFrames' 'Chrome for rendering' 'DRYRUN' 'would be downloaded' }
    elseif ($ok) { Add-Result 'HyperFrames' 'Chrome for rendering' 'INSTALLED' 'ok' } else { Add-Result 'HyperFrames' 'Chrome for rendering' 'FAILED' 'see the log file' }
}

function Initialize-SkillLinks {
    $skillsDir = Join-Path $script:Root 'skills'
    if (-not (Test-Path -LiteralPath $skillsDir)) { Add-Result 'Skills' 'project skills' 'SKIPPED' 'no skills folder (copy it from the original machine or the repository)'; return }
    $linkDir = Join-Path $script:Root '.claude\skills'
    $made = 0; $present = 0
    foreach ($d in @(Get-ChildItem -LiteralPath $skillsDir -Directory | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') })) {
        $link = Join-Path $linkDir $d.Name
        if (Test-Path -LiteralPath $link) {
            # A link left over from a renamed or moved folder points at an old path: recreate it (removing a link never touches the skill folder)
            $item = Get-Item -LiteralPath $link -Force
            $stale = ($item.LinkType -eq 'Junction') -and (-not ($item.Target | Where-Object { $_ -eq $d.FullName }))
            if (-not $stale) { $present++; continue }
            if (-not (Invoke-Action "Replace stale skill link $($d.Name)" { [IO.Directory]::Delete($link, $false); New-Item -ItemType Junction -Path $link -Target $d.FullName | Out-Null })) { continue }
            $made++; continue
        }
        if (Invoke-Action "Link skill $($d.Name) into .claude\skills" { New-Item -ItemType Directory -Force -Path $linkDir | Out-Null; New-Item -ItemType Junction -Path $link -Target $d.FullName | Out-Null }) { $made++ }
    }
    if ($script:IsDryRun -and $made -gt 0) { Add-Result 'Skills' 'project skill links' 'DRYRUN' "$made link(s) would be created, $present already present" }
    else { Add-Result 'Skills' 'project skill links' $(if ($made -gt 0) { 'INSTALLED' } else { 'OK' }) "$made created, $present already present (Claude Code loads skills from .claude\skills)" }
    $global = Join-Path $env:USERPROFILE '.claude\skills\hyperframes'
    if (Test-Path -LiteralPath $global) { Add-Result 'Skills' 'HyperFrames skills (user level)' 'OK' '~\.claude\skills\hyperframes exists' }
    else { Add-Result 'Skills' 'HyperFrames skills (user level)' 'MANUAL' 'optional: run "npx hyperframes skills update" yourself to install the HyperFrames skills (hyperframes, hyperframes-cli, hyperframes-registry, media-use)' }
}

function Test-ClaudeCode {
    $cmd = Get-Command claude -ErrorAction SilentlyContinue
    if ($cmd) { Add-Result 'Claude Code' 'CLI' 'OK' ((Invoke-Native $cmd.Source @('--version')).Output.Trim()); return }
    $app = $null
    try { $app = Get-AppxPackage -Name 'Claude' -ErrorAction SilentlyContinue | Select-Object -First 1 } catch { }
    if ($app) { Add-Result 'Claude Code' 'Claude desktop app' 'OK' ("Claude desktop app " + $app.Version + " (Claude Code runs inside it; sign in there)"); return }
    if ($InstallClaudeCode) {
        $script:wingetOk = $false
        if (Install-WithWinget 'Anthropic.ClaudeCode' 'Claude Code') { Add-Result 'Claude Code' 'CLI' 'INSTALLED' 'open a NEW terminal, run "claude", and sign in (manual step)' }
        elseif ($script:IsDryRun) { Add-Result 'Claude Code' 'CLI' 'DRYRUN' 'would be installed with: winget install Anthropic.ClaudeCode' }
        else { Add-Result 'Claude Code' 'CLI' 'FAILED' 'winget install failed; use the PowerShell installer from https://code.claude.com/docs/en/setup' }
        return
    }
    Add-Result 'Claude Code' 'CLI or desktop app' 'MANUAL' 'not found. Install the desktop app from https://claude.com/download, or re-run with -InstallClaudeCode, or run: irm https://claude.ai/install.ps1 | iex . Then sign in (cannot be automated).'
}

function Initialize-Templates {
    $map = @(
        @{ From = 'templates\clip-log.template.csv'; To = 'references\flow-prompts\clip-log.csv' },
        @{ From = 'templates\episode-log.template.csv'; To = 'references\episode-log.csv' },
        @{ From = 'templates\voice.template.md'; To = 'brand-kit\voice.md' },
        @{ From = 'templates\style-bible.template.md'; To = 'references\flow-prompts\style-bible.md' }
    )
    foreach ($m in $map) {
        $from = Join-Path $script:Root $m.From; $to = Join-Path $script:Root $m.To
        if (Test-Path -LiteralPath $to) { Add-Result 'Templates' $m.To 'OK' 'exists (not overwritten)'; continue }
        if (-not (Test-Path -LiteralPath $from)) { Add-Result 'Templates' $m.To 'SKIPPED' "template $($m.From) not found"; continue }
        if (Invoke-Action "Create $($m.To) from its template" { Copy-Item -LiteralPath $from -Destination $to }) { Add-Result 'Templates' $m.To $(if ($script:IsDryRun) { 'DRYRUN' } else { 'INSTALLED' }) 'created from template' }
    }
}

function Initialize-GitRepository {
    if (-not $InitGit) { return }
    $git = Get-Command git -ErrorAction SilentlyContinue
    if (-not $git) { Add-Result 'Git' 'repository' 'MANUAL' 'Git is not installed (use -InstallGit, then re-run)'; return }
    if (Test-Path -LiteralPath (Join-Path $script:Root '.git')) { Add-Result 'Git' 'repository' 'OK' 'already a repository'; return }
    $null = Invoke-Action 'git init and create .gitignore (if missing)' {
        $null = Invoke-Native $git.Source @('init') $script:Root
        $gi = Join-Path $script:Root '.gitignore'; $tpl = Join-Path $script:Root 'templates\gitignore.template'
        if (-not (Test-Path -LiteralPath $gi) -and (Test-Path -LiteralPath $tpl)) { Copy-Item -LiteralPath $tpl -Destination $gi }
    }
    Add-Result 'Git' 'repository' $(if ($script:IsDryRun) { 'DRYRUN' } else { 'INSTALLED' }) 'initialised; nothing was committed (review .gitignore first)'
}

function Invoke-ModelPrefetch {
    if (-not $PrefetchModels) { Add-Result 'Models' 'Whisper small, Kokoro voice' 'SKIPPED' 'downloaded on first use (use -PrefetchModels to fetch now, about 1 GB)'; return }
    $venvPy = Join-Path $script:Root '.venv\Scripts\python.exe'
    $npx = Join-Path $script:Tools 'node\npx.cmd'
    if (-not (Test-Path -LiteralPath $venvPy)) { Add-Result 'Models' 'prefetch' 'SKIPPED' 'Python environment not ready'; return }
    $ok1 = Invoke-Action 'Download the Whisper "small" model (about 460 MB) into .tools\cache\whisper' {
        $r = Invoke-Native $venvPy @('-c', "import whisper; whisper.load_model('small')")
        if ($r.ExitCode -ne 0) { throw "whisper model download failed (exit code $($r.ExitCode))" }
    }
    $ok2 = Invoke-Action 'Download the Kokoro voice model (about 340 MB) into .tools\cache\hyperframes\tts' {
        $env:HYPERFRAMES_CACHE_DIR = Join-Path $script:Tools 'cache\hyperframes'
        $tmp = Join-Path ([IO.Path]::GetTempPath()) ('kokoro-setup-test-' + [guid]::NewGuid().ToString('N') + '.wav')
        try { $r = Invoke-Native $npx @('hyperframes', 'tts', 'Setup test.', '--voice', 'af_heart', '-o', $tmp) $script:Root; if ($r.ExitCode -ne 0) { throw "voice model download failed (exit code $($r.ExitCode))" } }
        finally { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue; Remove-Item Env:\HYPERFRAMES_CACHE_DIR -ErrorAction SilentlyContinue }
    }
    if ($script:IsDryRun) { Add-Result 'Models' 'Whisper small, Kokoro voice' 'DRYRUN' 'would be downloaded' }
    elseif ($ok1 -and $ok2) { Add-Result 'Models' 'Whisper small, Kokoro voice' 'INSTALLED' 'ready' }
    else { Add-Result 'Models' 'Whisper small, Kokoro voice' 'FAILED' 'see the log file' }
}

function Write-Report {
    $counts = $script:Results | Group-Object Status | ForEach-Object { "{0}: {1}" -f $_.Name, $_.Count }
    $lines = New-Object System.Collections.Generic.List[string]
    $lines.Add("# Setup report")
    $lines.Add("")
    $lines.Add(("- Date: {0}" -f $script:Started.ToString('yyyy-MM-dd HH:mm')))
    $lines.Add("- Project root: ``$($script:Root)``")
    $lines.Add(("- Mode: {0}" -f $(if ($script:IsDryRun) { 'DRY RUN (nothing was changed)' } else { 'real run' })))
    $lines.Add(("- Totals: {0}" -f ($counts -join ', ')))
    $lines.Add("")
    $lines.Add("| Step | Item | Status | Detail |")
    $lines.Add("|---|---|---|---|")
    foreach ($r in $script:Results) { $lines.Add(("| {0} | {1} | {2} | {3} |" -f $r.Step, $r.Item, $r.Status, (($r.Detail -replace '\|', '/') -replace "`r?`n", ' '))) }
    $manual = @($script:Results | Where-Object { $_.Status -in @('MANUAL', 'FAILED') })
    $lines.Add("")
    $lines.Add("## Still to do by hand")
    if ($manual.Count -eq 0) { $lines.Add("Nothing. Everything required was set up or already present.") }
    else { foreach ($m in $manual) { $lines.Add(("- **{0} / {1}** ({2}): {3}" -f $m.Step, $m.Item, $m.Status, $m.Detail)) } }
    $lines.Add("")
    $lines.Add("## Next steps")
    $lines.Add("1. Open PowerShell in the project folder and run: ``. .\enable-local-tools.ps1``")
    $lines.Add("2. Check everything: ``.\scripts\verify-environment.ps1``")
    $lines.Add("3. Start Claude Code in this folder, then follow documentation\quick-start.md")
    return ($lines -join "`r`n")
}

# ---------------------------------------------------------------- main
$script:Root = Resolve-Root
$script:Tools = Join-Path $script:Root '.tools'
$script:SysPython = $null

Write-Host ""
Write-Host "AI video production setup" -ForegroundColor Cyan
Write-Host ("Project root: {0}" -f $script:Root)
if ($script:IsDryRun) { Write-Host "DRY RUN: nothing will be changed." -ForegroundColor Cyan }

if (-not (Test-Preflight)) { Write-Log 'Preflight failed; nothing was installed.' 'ERROR'; exit 1 }
Initialize-Log
Initialize-Directories
Enter-ProjectEnvironment
Install-Prerequisites
Install-LocalNode
Install-LocalFFmpeg
Install-NpmPackages
Install-PythonEnvironment
Install-HyperFramesBrowser
Initialize-SkillLinks
Test-ClaudeCode
Initialize-Templates
Initialize-GitRepository
Invoke-ModelPrefetch

if (-not $SkipVerify -and -not $script:IsDryRun) {
    $verify = Join-Path $PSScriptRoot 'verify-environment.ps1'
    if (Test-Path -LiteralPath $verify) {
        Write-Log 'Running verify-environment.ps1' 'STEP'
        $v = @(& $verify -ProjectRoot $script:Root -PassThru -Quiet)
        $failed = @($v | Where-Object { $_.Required -and $_.Status -eq 'FAIL' })
        if ($failed.Count -eq 0) { Add-Result 'Verify' 'mandatory checks' 'OK' ("{0} checks run, no mandatory failure" -f $v.Count) }
        else { Add-Result 'Verify' 'mandatory checks' 'FAILED' (($failed | ForEach-Object { $_.Name }) -join ', ') }
    }
}

$report = Write-Report
if ($script:IsDryRun) { Write-Host ""; Write-Host $report }
else {
    $reportPath = Join-Path $script:Root ("logs\setup-report-{0}.md" -f $script:Started.ToString('yyyyMMdd-HHmmss'))
    Set-Content -LiteralPath $reportPath -Value $report -Encoding UTF8
    Write-Host ""
    Write-Log "Report: $reportPath" 'OK'
    Write-Log "Log:    $script:LogFile" 'OK'
}
$fails = @($script:Results | Where-Object { $_.Status -eq 'FAILED' }).Count
$manuals = @($script:Results | Where-Object { $_.Status -eq 'MANUAL' }).Count
Write-Host ""
if ($fails -gt 0) { Write-Host "Finished with $fails failure(s). See the report and log." -ForegroundColor Red; exit 1 }
if ($manuals -gt 0) { Write-Host "Finished. $manuals step(s) need you (see 'Still to do by hand' in the report)." -ForegroundColor Yellow; exit 0 }
Write-Host "Finished. The environment is ready." -ForegroundColor Green
exit 0
