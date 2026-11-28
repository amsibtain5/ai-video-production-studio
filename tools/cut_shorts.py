#!/usr/bin/env python
"""cut_shorts.py - cut vertical Shorts out of a long (16:9) video.

  cut-shorts <video> --clips "01:10-01:55,03:20-04:05@left" [--srt full.srt]
             [--clips-file clips.txt] [--focus center] [--fit crop|blur]
             [--caption-style bold|yellow] [--name NAME] [--out-dir DIR] [--no-loudnorm]

Each clip is START-END (SS, MM:SS or HH:MM:SS), optionally followed by @focus:
  @left  @center  @right  or a number 0.0 (far left) to 1.0 (far right).
A clips file has one clip per line:  START-END [@focus] [label words...]   (# starts a comment)

For every clip it cuts the segment, crops it to 9:16 around the chosen focus (or fits it on a blurred
background with --fit blur), burns in captions cut from the full SRT and re-timed to the clip,
matches loudness to -14 LUFS and saves exports/<name>/shorts/<name>_short01.mp4 ...
It also writes shorts.csv listing every clip. The crop is a fixed window: it does not follow the subject.
Pair it with the yt-shorts skill, which picks the moments.
"""
import argparse, csv, json, re, shutil, subprocess, sys, tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import export_formats as ef   # reuse probing, loudness and caption styles

ROOT = ef.ROOT
FOCUS_WORDS = {"left": 0.0, "center": 0.5, "centre": 0.5, "right": 1.0}
W, H = 1080, 1920


def parse_time(s):
    parts = s.strip().split(":")
    try:
        vals = [float(p) for p in parts]
    except ValueError:
        sys.exit(f"bad time '{s}' (use SS, MM:SS or HH:MM:SS)")
    t = 0.0
    for v in vals:
        t = t * 60 + v
    return t


def parse_focus(s, default):
    if s is None:
        return default
    s = s.strip().lower()
    if s in FOCUS_WORDS:
        return FOCUS_WORDS[s]
    try:
        v = float(s)
    except ValueError:
        sys.exit(f"bad focus '{s}' (left, center, right or 0.0 to 1.0)")
    if not 0.0 <= v <= 1.0:
        sys.exit(f"focus must be between 0.0 and 1.0, got {v}")
    return v


def parse_clip(text, default_focus):
    """'01:10-01:55 @left some label' -> (start, end, focus, label)"""
    text = text.split("#", 1)[0].strip()
    m = re.match(r"^([\d:.]+)\s*-\s*([\d:.]+)\s*(?:@(\S+))?\s*(.*)$", text)
    if not m:
        sys.exit(f"cannot read clip '{text}' (expected START-END[@focus] [label])")
    start, end = parse_time(m.group(1)), parse_time(m.group(2))
    if end <= start:
        sys.exit(f"clip '{text}': end must be after start")
    return start, end, parse_focus(m.group(3), default_focus), m.group(4).strip()


def read_srt(path):
    cues = []
    blocks = re.split(r"\n\s*\n", Path(path).read_text(encoding="utf-8-sig", errors="replace").replace("\r", "").strip())
    for b in blocks:
        lines = b.split("\n")
        for i, ln in enumerate(lines):
            m = re.match(r"(\d+):(\d+):(\d+)[,.](\d+)\s*-->\s*(\d+):(\d+):(\d+)[,.](\d+)", ln)
            if m:
                g = list(map(int, m.groups()))
                a = g[0] * 3600 + g[1] * 60 + g[2] + g[3] / 10 ** len(m.group(4))
                z = g[4] * 3600 + g[5] * 60 + g[6] + g[7] / 10 ** len(m.group(8))
                cues.append((a, z, "\n".join(lines[i + 1:]).strip()))
                break
    return cues


def ts(sec):
    ms = int(round(sec * 1000))
    return f"{ms // 3600000:02d}:{ms // 60000 % 60:02d}:{ms // 1000 % 60:02d},{ms % 1000:03d}"


def write_clip_srt(cues, start, end, dest):
    n = 0
    out = []
    for a, z, text in cues:
        if z <= start or a >= end or not text:
            continue
        n += 1
        out.append(f"{n}\n{ts(max(a, start) - start)} --> {ts(min(z, end) - start)}\n{text}\n")
    Path(dest).write_text("\n".join(out), encoding="utf-8")
    return n


def measure(src, start, dur):
    r = subprocess.run([ef.exe("ffmpeg"), "-hide_banner", "-nostats", "-ss", f"{start:.3f}", "-t", f"{dur:.3f}", "-i", str(src),
                        "-vn", "-af", "loudnorm=I=-14:TP=-1.5:LRA=11:print_format=json", "-f", "null", "-"],
                       capture_output=True, text=True, encoding="utf-8", errors="replace")
    m = re.search(r"\{[^{}]*\"input_i\"[^{}]*\}", r.stderr, re.S)
    if not m:
        return None
    d = json.loads(m.group(0))
    try:
        return None if float(d["input_i"]) < -60 else d
    except ValueError:
        return None


def video_chain(sw, sh, focus, fit, has_srt, style):
    t = ef.TARGETS["vertical"]
    if abs(sw / sh - W / H) < 0.01:
        chain = f"[0:v]scale={W}:{H},setsar=1[v0]"
    elif fit == "blur" or sw / sh < W / H:
        chain = (f"[0:v]split=2[a][b];[a]scale={W}:{H}:force_original_aspect_ratio=increase,crop={W}:{H},boxblur=30:6[bg];"
                 f"[b]scale={W}:{H}:force_original_aspect_ratio=decrease[fg];[bg][fg]overlay=(W-w)/2:(H-h)/2,setsar=1[v0]")
    else:
        cw = "trunc(ih*9/16/2)*2"
        chain = f"[0:v]crop=w={cw}:h=ih:x='(iw-{cw})*{focus:.3f}':y=0,scale={W}:{H},setsar=1[v0]"
    if has_srt:
        u = lambda px: round(px * 288 / H, 2)
        st = (f"FontName=Arial,FontSize={u(t['fs'])},Bold=1,Outline={u(4)},Shadow=0,"
              f"MarginV={u(t['mv'])},MarginL={u(60)},MarginR={u(60)},{ef.STYLES[style]}")
        chain += f";[v0]subtitles=subs.srt:force_style='{st}'[v]"
    else:
        chain += ";[v0]null[v]"
    return chain


def main():
    ap = argparse.ArgumentParser(description="Cut vertical Shorts out of a long video.")
    ap.add_argument("video")
    ap.add_argument("--clips", help='comma-separated clips, e.g. "01:10-01:55,03:20-04:05@left"')
    ap.add_argument("--clips-file", help="text file, one clip per line")
    ap.add_argument("--srt", help="subtitles for the FULL video (cut and re-timed per clip)")
    ap.add_argument("--focus", default="center", help="left, center, right or 0.0-1.0 (default center)")
    ap.add_argument("--fit", choices=["crop", "blur"], default="crop")
    ap.add_argument("--caption-style", choices=list(ef.STYLES), default="bold")
    ap.add_argument("--name")
    ap.add_argument("--out-dir")
    ap.add_argument("--no-loudnorm", action="store_true")
    ap.add_argument("--crf", type=int, default=20)
    a = ap.parse_args()

    src = Path(a.video).resolve()
    if not src.exists():
        sys.exit(f"file not found: {src}")
    default_focus = parse_focus(a.focus, 0.5)
    raw = []
    if a.clips:
        raw += [c for c in a.clips.split(",") if c.strip()]
    if a.clips_file:
        raw += [l for l in Path(a.clips_file).read_text(encoding="utf-8-sig").splitlines() if l.split("#", 1)[0].strip()]
    if not raw:
        sys.exit("no clips given: use --clips \"01:10-01:55,03:20-04:05\" or --clips-file clips.txt")
    clips = [parse_clip(c, default_focus) for c in raw]

    sw, sh, has_audio, dur = ef.probe(src)
    for s, e, _, lab in clips:
        if s >= dur:
            sys.exit(f"clip starts at {s:.1f}s but the video is only {dur:.1f}s long")
    cues = read_srt(a.srt) if a.srt else []
    if a.srt and not cues:
        print("warning: no cues could be read from the subtitle file")

    name = a.name or re.sub(r"[^A-Za-z0-9._-]+", "-", src.stem).strip("-")
    out_dir = Path(a.out_dir).resolve() if a.out_dir else ROOT / "exports" / name / "shorts"
    out_dir.mkdir(parents=True, exist_ok=True)
    print(f"source: {src.name}  {sw}x{sh}  {dur:.1f}s  audio={'yes' if has_audio else 'no'}  clips={len(clips)}")
    if sw / sh < W / H - 0.01:
        print("note: source is taller than 9:16, using the blurred-background fit")

    rows = []
    with tempfile.TemporaryDirectory() as tmp:
        for i, (s, e, focus, label) in enumerate(clips, 1):
            e = min(e, dur)
            length = e - s
            out = out_dir / f"{name}_short{i:02d}.mp4"
            n_cues = write_clip_srt(cues, s, e, Path(tmp) / "subs.srt") if cues else 0
            has_srt = n_cues > 0
            if cues and not has_srt:
                print(f"  short{i:02d}: no subtitle cues in {s:.0f}-{e:.0f}s, exporting without captions")
            af = None
            if has_audio and not a.no_loudnorm:
                af = ef.audio_filter(measure(src, s, length)) + f",afade=t=in:d=0.1,afade=t=out:st={max(length - 0.2, 0):.2f}:d=0.2"
            cmd = [ef.exe("ffmpeg"), "-y", "-loglevel", "error", "-ss", f"{s:.3f}", "-t", f"{length:.3f}", "-i", str(src),
                   "-filter_complex", video_chain(sw, sh, focus, a.fit, has_srt, a.caption_style), "-map", "[v]"]
            if has_audio:
                cmd += ["-map", "0:a:0"] + (["-af", af] if af else []) + ["-c:a", "aac", "-b:a", "192k"]
            cmd += ["-c:v", "libx264", "-preset", "medium", "-crf", str(a.crf), "-pix_fmt", "yuv420p", "-movflags", "+faststart", str(out)]
            r = subprocess.run(cmd, cwd=tmp, capture_output=True, text=True, encoding="utf-8", errors="replace")
            if r.returncode != 0:
                sys.exit(f"short{i:02d} failed: {r.stderr.strip()[-500:]}")
            warn = "  (under 5 s)" if length < 5 else ("  (over 3 min: check the platform limit)" if length > 180 else "")
            print(f"  short{i:02d}  {s:7.1f}-{e:7.1f}s  {length:5.1f}s  focus={focus:.2f}  captions={n_cues:>3}  {out.name}{warn}")
            rows.append([out.name, f"{s:.2f}", f"{e:.2f}", f"{length:.2f}", f"{focus:.2f}", n_cues, label])
    with open(out_dir / "shorts.csv", "w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(["file", "start_s", "end_s", "length_s", "focus", "caption_cues", "label"])
        w.writerows(rows)
    print(f"saved in: {out_dir}")
    print("before posting: write a new first line for each Short (/yt-shorts) and label AI content, see brand-kit/ai-disclosure-checklist.md")


if __name__ == "__main__":
    main()
