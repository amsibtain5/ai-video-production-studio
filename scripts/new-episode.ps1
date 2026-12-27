<#
.SYNOPSIS
    Creates the folders and starter files for a new video episode. Never overwrites anything.

.DESCRIPTION
    Creates raw\EPxx, projects\EPxx-<slug>, exports\EPxx (+ thumbnails), references\EPxx\EPxx_brief.md
    (from templates\episode-brief.template.md) and one row in references\episode-log.csv.
    Existing folders, files and log rows are left untouched.

.PARAMETER Episode      Episode id, for example EP02.
.PARAMETER Slug         Short folder name for the project, for example rainy-city (default: derived from -Title or "untitled").
.PARAMETER Title        Working title for the brief and the log.
.PARAMETER ProjectRoot  Project folder. Default: the parent of the scripts folder.
.PARAMETER DryRun       Show what would be created.

.EXAMPLE
    .\scripts\new-episode.ps1 -Episode EP02 -Title "My First Video" -Slug my-topic
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][ValidatePattern('^EP\d{2,}$')][string]$Episode,
    [string]$Slug,
    [string]$Title,
    [string]$ProjectRoot,
    [switch]$DryRun
)
Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
if ($ProjectRoot) { $Root = [IO.Path]::GetFullPath($ProjectRoot) } else { $Root = [IO.Path]::GetFullPath((Split-Path -Parent $PSScriptRoot)) }
if (-not (Test-Path -LiteralPath $Root)) { throw "Project root not found: $Root" }

if (-not $Slug) { $src = if ($Title) { $Title } else { 'untitled' }; $Slug = ($src.ToLower() -replace '[^a-z0-9]+', '-').Trim('-'); if (-not $Slug) { $Slug = 'untitled' } }
$utf8 = New-Object Text.UTF8Encoding $false

function Step([string]$Text, [scriptblock]$Do) { if ($DryRun) { Write-Host "[DRY-RUN] Would: $Text" -ForegroundColor Cyan } else { Write-Host $Text; & $Do } }

foreach ($d in @("raw\$Episode", "projects\$Episode-$Slug", "exports\$Episode", "exports\$Episode\thumbnails")) {
    $p = Join-Path $Root $d
    if (Test-Path -LiteralPath $p) { Write-Host "exists   $d" -ForegroundColor DarkGray }
    else { Step "create   $d" { New-Item -ItemType Directory -Force -Path $p | Out-Null } }
}

$briefPath = Join-Path $Root "references\${Episode}\${Episode}_brief.md"
$tpl = Join-Path $Root 'templates\episode-brief.template.md'
if (Test-Path -LiteralPath $briefPath) { Write-Host "exists   references\${Episode}\${Episode}_brief.md" -ForegroundColor DarkGray }
elseif (-not (Test-Path -LiteralPath $tpl)) { Write-Warning 'templates\episode-brief.template.md not found; brief not created.' }
else {
    Step "create   references\${Episode}\${Episode}_brief.md (from template)" {
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $briefPath) | Out-Null
        $t = [IO.File]::ReadAllText($tpl)
        $t = $t.Replace('{{EPISODE}}', $Episode).Replace('{{TITLE}}', $(if ($Title) { $Title } else { '(working title)' })).Replace('{{SLUG}}', $Slug).Replace('{{DATE}}', (Get-Date -Format 'yyyy-MM-dd'))
        [IO.File]::WriteAllText($briefPath, $t, $utf8)
    }
}

$log = Join-Path $Root 'references\episode-log.csv'
if (-not (Test-Path -LiteralPath $log)) { Write-Warning 'references\episode-log.csv not found (run setup-video-production.ps1 first); log row not added.' }
else {
    $rows = @(Import-Csv -LiteralPath $log)
    if ($rows | Where-Object { $_.episode -eq $Episode }) { Write-Host "exists   episode-log.csv row for $Episode" -ForegroundColor DarkGray }
    else {
        $header = ([IO.File]::ReadAllLines($log) | Select-Object -First 1) -split ','
        $vals = foreach ($h in $header) {
            $h = $h.Trim('"')
            switch ($h) { 'episode' { $Episode } 'working_title' { [string]$Title } 'status' { 'planning' } default { '' } }
        }
        $line = ($vals | ForEach-Object { '"' + (([string]$_) -replace '"', '""') + '"' }) -join ','
        Step "append   episode-log.csv row for $Episode" { [IO.File]::AppendAllText($log, $line + "`r`n", $utf8) }
    }
}
Write-Host ""
Write-Host "Next: put the generated clips in raw\$Episode (named ${Episode}_S01.mp4, ${Episode}_S02.mp4 ...) and fill references\${Episode}\${Episode}_brief.md." -ForegroundColor Green
