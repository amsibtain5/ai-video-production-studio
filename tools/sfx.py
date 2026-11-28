#!/usr/bin/env python
"""Search and download free SFX / music (CC licensed) via the Openverse API.

  sfx search whoosh                 # sound effects (default)
  sfx search "lofi chill" --music   # music
  sfx get 3                         # download result #3 from the last search
  sfx get <openverse-id>            # or by id
  sfx list                          # what is already downloaded

Only CC0 / public-domain sounds are searched and downloaded (no credit, no creator strikes).
Downloads go to assets/sfx or assets/music and are logged in assets/attributions.md.
Optional: set OPENVERSE_CLIENT_ID / OPENVERSE_CLIENT_SECRET for higher rate limits.
"""
import argparse, json, os, re, sys, urllib.parse, urllib.request, urllib.error
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"
CACHE = ROOT / ".tools" / "cache"
LAST = CACHE / "last_search.json"
API = "https://api.openverse.org/v1"
UA = "local-video-editor/1.0"

SFX_SOURCES = "freesound,wikimedia_audio"
MUSIC_SOURCES = "jamendo,wikimedia_audio"


def http(url, headers=None, data=None):
    req = urllib.request.Request(url, data=data, headers={"User-Agent": UA, **(headers or {})})
    return urllib.request.urlopen(req, timeout=60)


def token():
    cid, sec = os.environ.get("OPENVERSE_CLIENT_ID"), os.environ.get("OPENVERSE_CLIENT_SECRET")
    if not (cid and sec):
        return None
    body = urllib.parse.urlencode({"grant_type": "client_credentials", "client_id": cid, "client_secret": sec}).encode()
    try:
        return json.load(http(f"{API}/auth_tokens/token/", data=body))["access_token"]
    except Exception:
        return None


def api_get(path, params):
    headers = {}
    t = token()
    if t:
        headers["Authorization"] = f"Bearer {t}"
    try:
        return json.load(http(f"{API}{path}?{urllib.parse.urlencode(params)}", headers))
    except urllib.error.HTTPError as e:
        if e.code == 429:
            sys.exit("Rate limit hit (anonymous: 20/min, 200/day). Wait, or set OPENVERSE_CLIENT_ID/SECRET.")
        sys.exit(f"API error {e.code}: {e.reason}")


def lic(r):
    v = r.get("license_version") or ""
    return f"{r['license'].upper()}{' ' + v if v else ''}"


def cmd_search(a):
    music = a.music
    kinds = {"commercial": "commercial,modification", "cc0": None, "any": None}
    params = {"q": a.query, "page_size": 20, "source": a.source or (MUSIC_SOURCES if music else SFX_SOURCES)}
    if a.license == "cc0":
        params["license"] = "cc0,pdm"  # public domain only: no credit, no creator claims
    elif kinds[a.license]:
        params["license_type"] = kinds[a.license]
    lo, hi = (a.min, a.max) if (a.min or a.max) else ((30, None) if music else (None, 30))
    out, page = [], 1
    while len(out) < a.n and page <= 5:
        params["page"] = page
        res = api_get("/audio/", params).get("results", [])
        if not res:
            break
        for r in res:
            d = (r.get("duration") or 0) / 1000
            if lo and d < lo or hi and d > hi:
                continue
            if a.license == "cc0" and r["license"] not in ("cc0", "pdm"):
                continue
            out.append(r)
        page += 1
    out = out[: a.n]
    CACHE.mkdir(parents=True, exist_ok=True)
    LAST.write_text(json.dumps({"music": music, "results": out}), encoding="utf-8")
    if not out:
        print("No results. Try other words, --license any, or --max / --min.")
        return
    for i, r in enumerate(out, 1):
        d = (r.get("duration") or 0) / 1000
        print(f"{i:>2}. {r['title'][:48]:<48} {d:>6.1f}s  {lic(r):<11} {r['source']:<9} {r.get('creator') or '?'}")
    print(f"\n-> download with: sfx get <number>   (type: {'music' if music else 'sfx'})")


def slug(s):
    return re.sub(r"[^A-Za-z0-9]+", "-", s).strip("-")[:50] or "audio"


def cmd_get(a):
    last = json.loads(LAST.read_text(encoding="utf-8")) if LAST.exists() else {"results": [], "music": False}
    target = None
    for ref in a.refs:
        if ref.isdigit() and 1 <= int(ref) <= len(last["results"]):
            target = last["results"][int(ref) - 1]
        else:
            target = api_get(f"/audio/{ref}/", {})
        download(target, a.music or last.get("music", False), a.wav)


def download(r, music, wav):
    if r["license"] not in ("cc0", "pdm") and not os.environ.get("SFX_ALLOW_ATTRIBUTION"):
        print(f"SKIPPED '{r['title']}': license {lic(r)} needs credit. Only CC0/public-domain sounds are downloaded.")
        return
    url, ext = r["url"], r.get("filetype") or "mp3"
    if wav:
        alt = next((f for f in r.get("alt_files") or [] if f.get("filetype") == "wav"), None)
        if alt and "freesound.org/apiv2" not in alt["url"]:
            url, ext = alt["url"], "wav"
        else:
            print("  (no direct WAV available without a Freesound key; using the MP3 preview)")
    folder = ASSETS / ("music" if music else "sfx")
    folder.mkdir(parents=True, exist_ok=True)
    dest = folder / f"{slug(r['title'])}_{r['id'][:8]}.{ext}"
    if not dest.exists():
        with http(url) as resp, open(dest, "wb") as f:
            f.write(resp.read())
    log = ASSETS / "attributions.md"
    line = f"- `{dest.name}` — {r.get('attribution') or r['title']} Source: {r.get('foreign_landing_url')}\n"
    if not log.exists() or dest.name not in log.read_text(encoding="utf-8"):
        with open(log, "a", encoding="utf-8") as f:
            f.write(line)
    need = r["license"] not in ("cc0", "pdm")
    print(f"saved {dest.relative_to(ROOT)}  [{lic(r)}]" + ("  -> credit required (logged in assets/attributions.md)" if need else "  -> no credit needed"))


def cmd_list(_):
    for sub in ("sfx", "music"):
        d = ASSETS / sub
        files = sorted(d.glob("*")) if d.exists() else []
        print(f"{sub}: {len(files)} file(s)")
        for f in files:
            print("  ", f.name)


def main():
    p = argparse.ArgumentParser(description="Search/download free SFX and music (Openverse).")
    s = p.add_subparsers(dest="cmd", required=True)
    a = s.add_parser("search"); a.add_argument("query")
    a.add_argument("--music", action="store_true", help="search music instead of SFX")
    a.add_argument("-n", type=int, default=10, help="number of results (default 10)")
    a.add_argument("--license", choices=["commercial", "cc0", "any"], default="cc0",
                   help="default cc0 = public domain only (no credit, no strikes)")
    a.add_argument("--source", help="override sources, comma separated (freesound,jamendo,wikimedia_audio)")
    a.add_argument("--min", type=float, help="min seconds"); a.add_argument("--max", type=float, help="max seconds")
    a.set_defaults(f=cmd_search)
    g = s.add_parser("get"); g.add_argument("refs", nargs="+", help="result number(s) or Openverse id(s)")
    g.add_argument("--music", action="store_true"); g.add_argument("--wav", action="store_true", help="prefer WAV if directly available")
    g.set_defaults(f=cmd_get)
    l = s.add_parser("list"); l.set_defaults(f=cmd_list)
    args = p.parse_args(); args.f(args)


if __name__ == "__main__":
    main()
