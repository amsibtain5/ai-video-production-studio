# Dot-source in PowerShell:  . .\enable-local-tools.ps1
# Puts the folder-local Node, FFmpeg and Python venv (Whisper, yt-dlp) first on PATH for this session only.
$root = $PSScriptRoot
$env:PATH = "$root\.tools\node;$root\.tools\ffmpeg\bin;$root\.venv\Scripts;$root\node_modules\.bin;$env:PATH"
$env:VIRTUAL_ENV = "$root\.venv"
$env:HYPERFRAMES_FFMPEG_PATH = "$root\.tools\ffmpeg\bin\ffmpeg.exe"    # HyperFrames ignores plain PATH entries
$env:HYPERFRAMES_FFPROBE_PATH = "$root\.tools\ffmpeg\bin\ffprobe.exe"
$env:XDG_CACHE_HOME = "$root\.tools\cache"   # Whisper models download to .tools\cache\whisper
Write-Host "AI video editor env active: node $(node --version), $((ffmpeg -version | Select-Object -First 1).Split(' ')[2])"

# yt-dlp needs a JS runtime for YouTube; use the local Node
# (run through python -m so the commands keep working if the folder is renamed or moved; the .exe launchers in .venv store absolute paths)
function yt-dlp { & "$root\.venv\Scripts\python.exe" -m yt_dlp --js-runtimes "node:$root\.tools\node\node.exe" @args }

# Whisper speech-to-text (same reason as above)
function whisper { & "$root\.venv\Scripts\python.exe" -m whisper @args }

# Free SFX / music search + download (Openverse)
function sfx { & "$root\.venv\Scripts\python.exe" "$root\tools\sfx.py" @args }

# Make sound effects from words, offline (Earshot):  earshot make "a deep whoosh" -o assets\sfx\whoosh_01.wav   |   earshot sounds
function earshot { $old = $env:EARSHOT_HOME; $env:EARSHOT_HOME = "$root\.tools\cache\earshot"; try { & "$root\.venv\Scripts\python.exe" -m earshot @args } finally { $env:EARSHOT_HOME = $old } }

# OpenFilm (github.com/openfilm/openfilm): a timeline editor in the browser that you and Claude share. Settings, browser and
# keys stay in .tools\, usage statistics are off.   openfilm open projects\EPxx-slug-openfilm   |   openfilm doctor
function openfilm {
    $set = @{ OPENFILM_HOME = "$root\.tools\openfilm"; OPENFILM_SKILLS = "$root\.tools\openfilm\skills"; OPENFILM_SAVED = "$root\.tools\openfilm\saved"
        OPENFILM_LIBRARY = "$root\projects\openfilm"; OPENFILM_EXPORTS = "$root\projects\openfilm\exports"; PLAYWRIGHT_BROWSERS_PATH = "$root\.tools\browsers"
        OPENFILM_NO_STATS = '1'; OPENFILM_NO_UPDATE_CHECK = '1' }
    $old = @{}; foreach ($k in $set.Keys) { $old[$k] = [Environment]::GetEnvironmentVariable($k); [Environment]::SetEnvironmentVariable($k, $set[$k]) }
    try { & "$root\.tools\node\node.exe" "$root\node_modules\openfilm\bin\openfilm.mjs" @args }
    finally { foreach ($k in $old.Keys) { [Environment]::SetEnvironmentVariable($k, $old[$k]) } }
}

# watch skill (github.com/bradautomates/claude-video): keep its config/cache inside the workspace
# instead of the user profile:  watch "<url-or-file>" --question "..."   |   watch-setup --json
function Invoke-WatchScript($script, $rest) {
    $h = "$root\.tools\home"; $bak = @($env:USERPROFILE, $env:HOME, $env:APPDATA)
    $env:USERPROFILE = $h; $env:HOME = $h; $env:APPDATA = "$h\AppData\Roaming"
    try { & "$root\.venv\Scripts\python.exe" "$root\skills\watch\scripts\$script" @rest }
    finally { $env:USERPROFILE, $env:HOME, $env:APPDATA = $bak }
}
function watch { Invoke-WatchScript 'watch.py' $args }
function watch-setup { Invoke-WatchScript 'setup.py' $args }

# One master video -> YouTube 16:9, Shorts/TikTok/Reels 9:16, feed 4:5 (loudness matched, optional captions)
function export-formats { & "$root\.venv\Scripts\python.exe" "$root\tools\export_formats.py" @args }

# Cut vertical Shorts out of a long video from a list of timestamps (crop focus, captions, loudness)
function cut-shorts { & "$root\.venv\Scripts\python.exe" "$root\tools\cut_shorts.py" @args }

# HyperFrames text-to-speech (kokoro) must use the workspace venv
$env:HYPERFRAMES_PYTHON = "$root\.venv\Scripts\python.exe"

# AI voiceover (Kokoro, local): speak "text" --voice af_heart -o out.wav  (model is kept in .tools\cache\hyperframes\tts)
function speak { $a = $args; $old = $env:HYPERFRAMES_CACHE_DIR; $env:HYPERFRAMES_CACHE_DIR = "$root\.tools\cache\hyperframes"; try { npx hyperframes tts @a } finally { $env:HYPERFRAMES_CACHE_DIR = $old } }
