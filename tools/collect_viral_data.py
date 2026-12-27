#!/usr/bin/env python
"""collect_viral_data.py - collect PUBLIC listing data (titles, views, durations) for niche research.

  .\\.venv\\Scripts\\python.exe tools\\collect_viral_data.py --queries "AI short story" "AI story animation" --out references\\EP02_viral_data.json

For each search it finds channels, then lists each channel's recent uploads (videos and Shorts) with yt-dlp
in --flat-playlist mode: metadata only, nothing is downloaded, no login, no cookies. Channels with fewer than
4 videos are skipped (a median needs at least 4). The output feeds the yt-viral skill:

  $env:PYTHONUTF8='1'; .\\.venv\\Scripts\\python.exe .claude\\skills\\yt-viral\\swipe.py references\\EP02_viral_data.json --min 2.0
"""
import argparse, collections, json, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
YTDLP = ROOT / ".venv" / "Scripts" / "yt-dlp.exe"
if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")


def flat(url, end):
    exe = str(YTDLP) if YTDLP.exists() else "yt-dlp"
    r = subprocess.run([exe, "--flat-playlist", "-J", "--playlist-end", str(end), "--no-warnings", url],
                       capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=180)
    try:
        return json.loads(r.stdout).get("entries") or []
    except Exception:
        return []


def main():
    ap = argparse.ArgumentParser(description="Collect public channel/video view data for niche research.")
    ap.add_argument("--queries", nargs="+", required=True, help='search phrases, e.g. "AI short story"')
    ap.add_argument("--out", required=True, help="output JSON path, e.g. references/EP02/EP02_viral_data.json")
    ap.add_argument("--per-query", type=int, default=20, help="search results to read per query (default 20)")
    ap.add_argument("--max-channels", type=int, default=10, help="channels to keep (default 10)")
    a = ap.parse_args()

    channels = collections.OrderedDict()
    for q in a.queries:
        for e in flat(f"ytsearch{a.per_query}:{q}", a.per_query):
            cu = e.get("channel_url") or e.get("uploader_url")
            if cu and cu not in channels:
                channels[cu] = e.get("channel") or e.get("uploader")
    print(f"candidate channels: {len(channels)}", file=sys.stderr)

    rows, kept = [], 0
    for cu, name in channels.items():
        if kept >= a.max_channels:
            break
        vids = flat(cu.rstrip("/") + "/videos", 25) + flat(cu.rstrip("/") + "/shorts", 15)
        vids = [v for v in vids if v.get("view_count") is not None]
        if len(vids) < 4:
            continue
        kept += 1
        for v in vids:
            rows.append({"channel": name, "title": v.get("title"), "views": v.get("view_count"),
                         "url": v.get("url"), "duration": v.get("duration")})
        print(f"  {name}: {len(vids)} videos", file=sys.stderr)

    out = Path(a.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(rows, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"saved {len(rows)} videos from {kept} channels -> {out}")


if __name__ == "__main__":
    main()
