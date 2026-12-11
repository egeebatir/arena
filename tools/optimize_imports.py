"""
Bol Gol Futbol — Texture Import & Logo Optimization Tool (Phase 2)
Safely updates Godot .png.import files for root game textures to Lossy WebP
with appropriate size_limit caps while leaving source crests/flags untouched.
Also archives original 1024x1024 game_logo.png and icon.png before resizing
them to 512x512 (preserving 100% RGBA transparent corners on game_logo.png).
"""
import argparse
import re
import shutil
from pathlib import Path
from PIL import Image

PROJECT_ROOT = Path(r"c:\Users\egebatir\Documents\futbol")
ARCHIVE_LOGOS_DIR = PROJECT_ROOT / ".archive" / "original_logos"

KEEP_LOSSLESS = {
    "match_btn_pitch_lines.png",
    "icon_background.png",
}

LOGO_OVERRIDES = {
    "game_logo.png": (1, 0.90, 512),
    "icon.png": (1, 0.90, 512),
    "eb studio 2.png": (1, 0.90, 256),
}

DEFAULT_GAME_TEX = (1, 0.88, 256)  # mode=1 (Lossy WebP), quality=0.88, size_limit=256


def update_import_file(imp_path: Path, mode: int, quality: float, size_limit: int, dry_run: bool) -> bool:
    txt = imp_path.read_text(encoding="utf-8", errors="ignore")
    if 'importer="texture"' not in txt:
        return False

    new_txt = txt
    new_txt = re.sub(r"^compress/mode=\d+", f"compress/mode={mode}", new_txt, flags=re.M)
    new_txt = re.sub(r"^compress/lossy_quality=[0-9.]+", f"compress/lossy_quality={quality}", new_txt, flags=re.M)
    new_txt = re.sub(r"^process/size_limit=\d+", f"process/size_limit={size_limit}", new_txt, flags=re.M)

    if new_txt != txt:
        if not dry_run:
            imp_path.write_text(new_txt, encoding="utf-8")
        return True
    return False


def optimize_raw_logos(dry_run: bool) -> list[str]:
    actions = []
    for name in ("game_logo.png", "icon.png"):
        src = PROJECT_ROOT / name
        if not src.exists():
            continue
        im = Image.open(src)
        w, h = im.size
        if w <= 512 and h <= 512:
            actions.append(f"SKIP {name} (already {w}x{h})")
            continue

        backup = ARCHIVE_LOGOS_DIR / f"{src.stem}_{w}x{h}{src.suffix}"
        if dry_run:
            actions.append(f"[DRY-RUN] Backup {name} -> {backup.relative_to(PROJECT_ROOT)} and resize {w}x{h} -> 512x512")
            continue

        ARCHIVE_LOGOS_DIR.mkdir(parents=True, exist_ok=True)
        if not backup.exists():
            shutil.copy2(src, backup)

        resized = im.resize((512, 512), Image.Resampling.LANCZOS)
        # Verify RGBA corners stay transparent for game_logo.png
        if name == "game_logo.png":
            if resized.mode != "RGBA":
                resized = resized.convert("RGBA")
            px = resized.load()
            for cx, cy in ((0, 0), (511, 0), (0, 511), (511, 511)):
                r, g, b, a = px[cx, cy]
                if a != 0:
                    px[cx, cy] = (r, g, b, 0)

        old_kb = src.stat().st_size / 1024
        resized.save(src, format="PNG", optimize=True)
        new_kb = src.stat().st_size / 1024
        actions.append(f"OPTIMIZED {name}: {w}x{h} ({old_kb:.1f} KB) -> 512x512 ({new_kb:.1f} KB) [backup saved]")
    return actions


def main():
    parser = argparse.ArgumentParser(description="Optimize Bol Gol Futbol texture imports and raw logos")
    parser.add_argument("--dry-run", action="store_true", help="Preview changes without writing files")
    args = parser.parse_args()

    print("=== 1. RAW LOGO OPTIMIZATION (with .archive backup) ===")
    for msg in optimize_raw_logos(args.dry_run):
        print(" ", msg)

    print("\n=== 2. ROOT .PNG.IMPORT OPTIMIZATION ===")
    changed = 0
    skipped = 0
    for imp in sorted(PROJECT_ROOT.glob("*.png.import")):
        png_name = imp.name[:-7]  # strip .import
        if png_name in KEEP_LOSSLESS:
            skipped += 1
            print(f"  KEEP LOSSLESS: {png_name}")
            continue
        mode, qual, lim = LOGO_OVERRIDES.get(png_name, DEFAULT_GAME_TEX)
        if update_import_file(imp, mode, qual, lim, args.dry_run):
            changed += 1
    tag = "[DRY-RUN] Would update" if args.dry_run else "Updated"
    print(f"  {tag} {changed} texture .import files (kept {skipped} lossless UI masks).")


if __name__ == "__main__":
    main()
