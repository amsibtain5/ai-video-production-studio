#!/usr/bin/env python
"""export_formats.py - one master video -> every platform format, loudness-matched.

  export-formats <video> [--srt subs.srt] [--targets youtube,vertical,feed]
                         [--fit blur|crop] [--caption-style bold|yellow]
                         [--name NAME] [--out-dir DIR] [--no-loudnorm] [--crf 20]
                         [--youtube-res 1440|1080|2160] [--vertical-res 2560|1920] [--sharpen 0.25]

Targets (default: all three)
  youtube   2560x1440  16:9   YouTube long-form (default 1440p: YouTube streams it with a better codec)
  vertical  1440x2560   9:16  YouTube Shorts, TikTok, Instagram Reels, Facebook Reels (default 1440p; --vertical-res 1920 for 1080x1920)
  feed      1080x1350   4:5   Facebook / Instagram feed

--fit blur  (default) keeps the whole picture and fills the gaps with a blurred copy.
--fit crop  fills the frame by cropping the sides (loses edges).
--sharpen    light contrast-adaptive sharpening (ffmpeg cas) after a lanczos upscale, before captions; 0 = off.
Audio is loudness-normalised to -14 LUFS / -1.5 dBTP (two-pass) so volume is consistent.
Captions (--srt) are burned in, placed above the app UI on vertical formats.
Output: exports/<name>/<name>_<format>.mp4
"""
import argparse, json, re, shutil, subprocess, sys, tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FFBIN = ROOT / ".tools" / "ffmpeg" / "bin"
if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

TARGETS = {
    # fs = caption font size in output pixels, mv = distance from the bottom edge in pixels
    "youtube": dict(w=2560, h=1440, tag="youtube_16x9", fs=75, mv=93, note="YouTube long-form"),
    "vertical": dict(w=1440, h=2560, tag="vertical_9x16", fs=88, mv=560, note="Shorts / TikTok / Reels"),
    "feed": dict(w=1080, h=1350, tag="feed_4x5", fs=58, mv=180, note="Facebook / Instagram feed"),
}
CLEAN_META = ["-map_metadata", "-1", "-map_chapters", "-1", "-fflags", "+bitexact", "-flags:v", "+bitexact",
              "-flags:a", "+bitexact", "-bsf:v", "filter_units=remove_types=6"]
STYLES = {  # libass colours are &HAABBGGRR
    "bold": "PrimaryColour=&H00FFFFFF,OutlineColour=&H00000000",
    "yellow": "PrimaryColour=&H0000FFFF,OutlineColour=&H00000000",
}


def exe(name):
    p = FFBIN / f"{name}.exe"
    return str(p) if p.exists() else (shutil.which(name) or name)


def probe(path):
    r = subprocess.run([exe("ffprobe"), "-v", "error", "-show_entries", "stream=codec_type,width,height:format=duration",
                        "-of", "json", str(path)], capture_output=True, text=True, encoding="utf-8")
    if r.returncode != 0:
        sys.exit(f"cannot read {path}: {r.stderr.strip()[-300:]}")
    j = json.loads(r.stdout)
    v = next((s for s in j["streams"] if s["codec_type"] == "video"), None)
    if not v:
        sys.exit("no video stream found")
    return v["width"], v["height"], any(s["codec_type"] == "audio" for s in j["streams"]), float(j["format"]["duration"])


def measure_loudness(path):
    cmd = [exe("ffmpeg"), "-hide_banner", "-nostats", "-i", str(path), "-vn",
           "-af", "loudnorm=I=-14:TP=-1.5:LRA=11:print_format=json", "-f", "null", "-"]
    r = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace")
    m = re.search(r"\{[^{}]*\"input_i\"[^{}]*\}", r.stderr, re.S)
    if not m:
        return None
    d = json.loads(m.group(0))
    try:
        if float(d["input_i"]) < -60:  # silent track: nothing to normalise
            return None
    except ValueError:
        return None
    return d


def audio_filter(m):
    base = "loudnorm=I=-14:TP=-1.5:LRA=11"
    if m:
        base += (f":measured_I={m['input_i']}:measured_TP={m['input_tp']}:measured_LRA={m['input_lra']}"
                 f":measured_thresh={m['input_thresh']}:offset={m['target_offset']}:linear=true")
    return base + ",aresample=48000"


def video_chain(src_w, src_h, t, fit, srt, style, sharpen=0.0):
    w, h = t["w"], t["h"]
    same = abs(src_w / src_h - w / h) < 0.01
    if same or fit == "crop":
        mode = "scale" if same else "crop"
        chain = (f"[0:v]scale={w}:{h}:flags=lanczos,setsar=1[v0]" if same else
                 f"[0:v]scale={w}:{h}:force_original_aspect_ratio=increase,crop={w}:{h},setsar=1[v0]")
    else:
        chain = (f"[0:v]split=2[a][b];[a]scale={w}:{h}:force_original_aspect_ratio=increase,crop={w}:{h},boxblur=30:6[bg];"
                 f"[b]scale={w}:{h}:force_original_aspect_ratio=decrease[fg];[bg][fg]overlay=(W-w)/2:(H-h)/2,setsar=1[v0]")
    if sharpen > 0:
        chain = chain[:-len("[v0]")] + f",cas=strength={sharpen}[v0]"
    if srt:
        # libass sizes SRT styles on a 288-unit-high canvas, so convert pixel values to those units
        u = lambda px: round(px * 288 / h, 2)
        st = (f"FontName=Arial,FontSize={u(t['fs'])},Bold=1,Outline={u(4)},Shadow=0,"
              f"MarginV={u(t['mv'])},MarginL={u(60)},MarginR={u(60)},{STYLES[style]}")
        chain += f";[v0]subtitles=subs.srt:force_style='{st}'[v]"
    else:
        chain += ";[v0]null[v]"
    return chain


def main():
    ap = argparse.ArgumentParser(description="Export one video to YouTube, Shorts/TikTok/Reels and feed formats.")
    ap.add_argument("video")
    ap.add_argument("--srt")
    ap.add_argument("--targets", default="youtube,vertical,feed")
    ap.add_argument("--fit", choices=["blur", "crop"], default="blur")
    ap.add_argument("--caption-style", choices=list(STYLES), default="bold")
    ap.add_argument("--name")
    ap.add_argument("--out-dir")
    ap.add_argument("--no-loudnorm", action="store_true")
    ap.add_argument("--crf", type=int, default=20)
    ap.add_argument("--youtube-res", type=int, choices=[1080, 1440, 2160], default=1440)
    ap.add_argument("--sharpen", type=float, default=0.25, help="cas strength 0-1 (0 = off)")
    ap.add_argument("--vertical-res", type=int, choices=[1920, 2560], default=2560)
    a = ap.parse_args()

    src = Path(a.video).resolve()
    if not src.exists():
        sys.exit(f"file not found: {src}")
    srt = Path(a.srt).resolve() if a.srt else None
    if srt and not srt.exists():
        sys.exit(f"subtitle file not found: {srt}")
    yh = a.youtube_res
    TARGETS["youtube"].update(w=yh * 16 // 9, h=yh, fs=round(56 * yh / 1080), mv=round(70 * yh / 1080))
    vh = a.vertical_res
    TARGETS["vertical"].update(w=vh * 9 // 16, h=vh, fs=round(66 * vh / 1920), mv=round(420 * vh / 1920))
    targets = [x.strip() for x in a.targets.split(",") if x.strip()]
    bad = [x for x in targets if x not in TARGETS]
    if bad:
        sys.exit(f"unknown target(s): {', '.join(bad)} (choose from {', '.join(TARGETS)})")

    name = a.name or re.sub(r"[^A-Za-z0-9._-]+", "-", src.stem).strip("-")
    out_dir = Path(a.out_dir).resolve() if a.out_dir else ROOT / "exports" / name
    out_dir.mkdir(parents=True, exist_ok=True)
    sw, sh, has_audio, dur = probe(src)
    print(f"source: {src.name}  {sw}x{sh}  {dur:.1f}s  audio={'yes' if has_audio else 'no'}")

    af = None
    if has_audio and not a.no_loudnorm:
        m = measure_loudness(src)
        af = audio_filter(m)
        print(f"loudness: measured {m['input_i']} LUFS -> target -14 LUFS" if m else "loudness: silent/unmeasurable, level left as is")

    with tempfile.TemporaryDirectory() as tmp:
        if srt:
            shutil.copy(srt, Path(tmp) / "subs.srt")   # short relative name avoids ffmpeg path-escaping problems
        for key in targets:
            t = TARGETS[key]
            out = out_dir / f"{name}_{t['tag']}.mp4"
            cmd = [exe("ffmpeg"), "-y", "-loglevel", "error", "-i", str(src),
                   "-filter_complex", video_chain(sw, sh, t, a.fit, bool(srt), a.caption_style, a.sharpen), "-map", "[v]"]
            if has_audio:
                cmd += ["-map", "0:a:0", "-af", af] if af else ["-map", "0:a:0"]
                cmd += ["-c:a", "aac", "-b:a", "192k"]
            cmd += CLEAN_META  # strip tool/encoder tags (renderer, Lavf, x264 SEI); AI disclosure is done at upload, not here
            cmd += ["-c:v", "libx264", "-preset", "medium", "-crf", str(a.crf), "-pix_fmt", "yuv420p",
                    "-movflags", "+faststart", str(out)]
            r = subprocess.run(cmd, cwd=tmp, capture_output=True, text=True, encoding="utf-8", errors="replace")
            if r.returncode != 0:
                sys.exit(f"export '{key}' failed: {r.stderr.strip()[-500:]}")
            print(f"  {t['w']}x{t['h']}  {out.name}  ({out.stat().st_size / 1e6:.1f} MB)  <- {t['note']}")
    if "vertical" in targets and dur > 180:
        print("note: vertical video is over 3 minutes; check each platform's current Shorts/Reels/TikTok limit.")
    print(f"saved in: {out_dir}")
    print("before posting: label AI-generated content - see brand-kit/ai-disclosure-checklist.md")


if __name__ == "__main__":
    main()
