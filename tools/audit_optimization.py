"""
Bol Gol Futbol — Asset, AAB Size & Runtime Optimization Auditor
Produces an exact baseline / after-optimization report across:
  1. AAB compressed breakdown & estimated per-device Play Store download size
  2. Unused / leaked files packed inside the AAB
  3. Oversized or Lossless (.ctex / .import) textures & duplicate raw PNGs
  4. Uncompressed audio files (.wav)
  5. GDScript dynamic load() / UI redraw hotspots
"""
import argparse
import collections
import json
import os
import re
import sys
import zipfile
from pathlib import Path

PROJECT_ROOT = Path(r"c:\Users\egebatir\Documents\futbol")
EXCLUDE_SCAN_DIRS = {
    ".git", ".godot", "android", "store_assets", ".archive", "archive",
    ".agents", "tests", "tools", "builds", "__pycache__"
}


def find_latest_aab(root: Path) -> Path | None:
    aabs = sorted(root.glob("*.aab"), key=lambda p: p.stat().st_mtime, reverse=True)
    return aabs[0] if aabs else None


def collect_referenced_text(root: Path) -> str:
    chunks = []
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = [d for d in dirnames if d not in EXCLUDE_SCAN_DIRS]
        for fn in filenames:
            if fn.endswith((".gd", ".tscn", ".tres", ".godot", ".cfg")):
                p = Path(dirpath) / fn
                try:
                    chunks.append(p.read_text(encoding="utf-8", errors="ignore"))
                except OSError:
                    pass
    return "\n".join(chunks)


def audit_aab(aab_path: Path, ref_text: str) -> dict:
    buckets = collections.Counter()
    abi_sizes = collections.Counter()
    unused_ctex = []
    used_ctex = []
    raw_pngs_in_assets = []
    leaked_non_game = []

    with zipfile.ZipFile(aab_path, "r") as z:
        total_aab_bytes = aab_path.stat().st_size
        for info in z.infolist():
            fn = info.filename
            cs = info.compress_size

            if fn.startswith("base/lib/"):
                abi = fn.split("/")[2]
                abi_sizes[abi] += cs
                buckets[f"lib/{abi}"] += cs
            elif "/assets/.godot/imported/" in fn:
                buckets["assets/.godot/imported"] += cs
            elif "/assets/" in fn:
                buckets["assets/(raw_other)"] += cs
            elif fn.startswith("base/dex/"):
                buckets["base/dex"] += cs
            else:
                buckets["base/other"] += cs

            if fn.endswith(".ctex"):
                base_name = os.path.basename(fn).split("-")[0]
                if base_name in ref_text:
                    used_ctex.append((cs, info.file_size, base_name, fn))
                else:
                    unused_ctex.append((cs, info.file_size, base_name, fn))

            if "/assets/" in fn and "/.godot/" not in fn and fn.lower().endswith((".png", ".jpg", ".jpeg", ".wav")):
                raw_pngs_in_assets.append((cs, fn))

            low = fn.lower()
            if any(k in low for k in (
                "store_assets/", "achievements_import/", "match_bg_options/",
                "eb studio 2", "logo 2.1", "archive/", ".md"
            )):
                leaked_non_game.append((cs, fn))

    arm64 = abi_sizes.get("arm64-v8a", 0)
    non_lib_total = sum(v for k, v in buckets.items() if not k.startswith("lib/"))
    est_user_download_arm64 = arm64 + non_lib_total

    return {
        "aab_name": aab_path.name,
        "aab_size_mb": round(total_aab_bytes / 1048576, 2),
        "est_arm64_download_mb": round(est_user_download_arm64 / 1048576, 2),
        "buckets_mb": {k: round(v / 1048576, 2) for k, v in buckets.most_common()},
        "unused_ctex_count": len(unused_ctex),
        "unused_ctex_mb": round(sum(x[0] for x in unused_ctex) / 1048576, 2),
        "unused_ctex_top": [
            {"kb": round(cs / 1024, 1), "name": name}
            for cs, _, name, _ in sorted(unused_ctex, reverse=True)[:15]
        ],
        "used_ctex_count": len(used_ctex),
        "used_ctex_mb": round(sum(x[0] for x in used_ctex) / 1048576, 2),
        "used_ctex_top": [
            {"kb": round(cs / 1024, 1), "name": name}
            for cs, _, name, _ in sorted(used_ctex, reverse=True)[:15]
        ],
        "raw_media_in_assets_mb": round(sum(x[0] for x in raw_pngs_in_assets) / 1048576, 2),
        "raw_media_top": [
            {"kb": round(cs / 1024, 1), "path": fn}
            for cs, fn in sorted(raw_pngs_in_assets, reverse=True)[:10]
        ],
        "leaked_count": len(leaked_non_game),
        "leaked_mb": round(sum(x[0] for x in leaked_non_game) / 1048576, 2),
    }


def audit_import_configs(root: Path) -> dict:
    lossless_count = 0
    lossy_count = 0
    unlimited_size_count = 0
    wav_files = []

    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = [d for d in dirnames if d not in EXCLUDE_SCAN_DIRS]
        for fn in filenames:
            p = Path(dirpath) / fn
            if fn.endswith(".import"):
                txt = p.read_text(encoding="utf-8", errors="ignore")
                if 'importer="texture"' in txt:
                    if "compress/mode=0" in txt:
                        lossless_count += 1
                    elif "compress/mode=1" in txt:
                        lossy_count += 1
                    if "process/size_limit=0" in txt:
                        unlimited_size_count += 1
            elif fn.lower().endswith(".wav"):
                wav_files.append({"kb": round(p.stat().st_size / 1024, 1), "path": str(p.relative_to(root))})

    return {
        "texture_imports_lossless": lossless_count,
        "texture_imports_lossy": lossy_count,
        "texture_imports_unlimited_size": unlimited_size_count,
        "wav_files": wav_files,
    }


def audit_gdscript_hotspots(root: Path) -> dict:
    targets = ["Global.gd", "main_menu.gd", "pitch.gd", "ball.gd", "welcome_screen.gd"]
    results = {}
    load_re = re.compile(r'(?<!pre)load\(\s*"res://[^"]+"')
    for name in targets:
        p = root / name
        if not p.exists():
            continue
        txt = p.read_text(encoding="utf-8", errors="ignore")
        lines = txt.splitlines()
        dynamic_loads = []
        for idx, line in enumerate(lines, 1):
            if load_re.search(line) and not line.strip().startswith("#"):
                dynamic_loads.append({"line": idx, "code": line.strip()[:110]})
        results[name] = {
            "lines": len(lines),
            "size_kb": round(p.stat().st_size / 1024, 1),
            "dynamic_static_path_loads": len(dynamic_loads),
            "samples": dynamic_loads[:8],
        }
    return results


def main():
    parser = argparse.ArgumentParser(description="Audit Bol Gol Futbol size & performance optimization targets")
    parser.add_argument("--aab", type=str, default=None, help="Specific AAB path (defaults to latest in project root)")
    parser.add_argument("--json", type=str, default=None, help="Optional path to save JSON report")
    args = parser.parse_args()

    aab_path = Path(args.aab) if args.aab else find_latest_aab(PROJECT_ROOT)
    ref_text = collect_referenced_text(PROJECT_ROOT)

    report = {
        "aab": audit_aab(aab_path, ref_text) if aab_path and aab_path.exists() else None,
        "imports": audit_import_configs(PROJECT_ROOT),
        "gdscript": audit_gdscript_hotspots(PROJECT_ROOT),
    }

    if args.json:
        Path(args.json).write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")

    # Human-readable summary
    print("=" * 64)
    print("BOL GOL FUTBOL — OPTIMIZATION AUDIT REPORT")
    print("=" * 64)
    if report["aab"]:
        a = report["aab"]
        print(f"AAB File:                  {a['aab_name']} ({a['aab_size_mb']} MB)")
        print(f"Est. arm64 User Download:  ~{a['est_arm64_download_mb']} MB")
        print("Breakdown (MB):")
        for k, v in a["buckets_mb"].items():
            print(f"  - {k:24s} {v:6.2f} MB")
        print(f"\nUnused .ctex in AAB:       {a['unused_ctex_count']} files ({a['unused_ctex_mb']} MB)")
        for u in a["unused_ctex_top"][:8]:
            print(f"  - {u['kb']:7.1f} KB  {u['name']}")
        print(f"\nUsed .ctex in AAB:         {a['used_ctex_count']} files ({a['used_ctex_mb']} MB)")
        for u in a["used_ctex_top"][:8]:
            print(f"  - {u['kb']:7.1f} KB  {u['name']}")
        print(f"\nRaw media in assets/:      {a['raw_media_in_assets_mb']} MB")
        for r in a["raw_media_top"][:6]:
            print(f"  - {r['kb']:7.1f} KB  {r['path']}")
        print(f"Leaked non-game files:     {a['leaked_count']} files ({a['leaked_mb']} MB)")

    imp = report["imports"]
    print("\nImport Settings:")
    print(f"  - Texture imports Lossless (mode=0):  {imp['texture_imports_lossless']}")
    print(f"  - Texture imports Lossy (mode=1):     {imp['texture_imports_lossy']}")
    print(f"  - Texture imports Unlimited size:     {imp['texture_imports_unlimited_size']}")
    print(f"  - Uncompressed WAV files:             {len(imp['wav_files'])}")
    for w in imp["wav_files"]:
        print(f"    * {w['kb']} KB  {w['path']}")

    print("\nGDScript Hotspots:")
    for fname, info in report["gdscript"].items():
        print(f"  - {fname:18s} {info['lines']:5d} lines | {info['size_kb']:5.1f} KB | runtime load(\"res://...\"): {info['dynamic_static_path_loads']}")


if __name__ == "__main__":
    main()
