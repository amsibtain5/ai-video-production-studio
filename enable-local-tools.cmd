@echo off
rem Run:  enable-local-tools.cmd   (use "call enable-local-tools.cmd" from other scripts)
set "ROOT=%~dp0"
set "PATH=%ROOT%.tools\node;%ROOT%.tools\ffmpeg\bin;%ROOT%.venv\Scripts;%ROOT%node_modules\.bin;%PATH%"
set "VIRTUAL_ENV=%ROOT%.venv"
set "HYPERFRAMES_FFMPEG_PATH=%ROOT%.tools\ffmpeg\bin\ffmpeg.exe"
set "HYPERFRAMES_FFPROBE_PATH=%ROOT%.tools\ffmpeg\bin\ffprobe.exe"
set "XDG_CACHE_HOME=%ROOT%.tools\cache"
echo AI video editor env active.

doskey yt-dlp="%ROOT%.venv\Scripts\python.exe" -m yt_dlp --js-runtimes "node:%ROOT%.tools\node\node.exe" $*

doskey whisper="%ROOT%.venv\Scripts\python.exe" -m whisper $*

doskey sfx=python "%ROOT%tools\sfx.py" $*

doskey export-formats=python "%ROOT%tools\export_formats.py" $*

doskey cut-shorts=python "%ROOT%tools\cut_shorts.py" $*

set "HYPERFRAMES_PYTHON=%ROOT%.venv\Scripts\python.exe"
