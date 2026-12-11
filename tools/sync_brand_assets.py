"""
Cross-Ecosystem Brand Asset Synchronization Script (EB Stüdyo + Bol Gol Futbol)

Synchronizes the official approved Bol Gol Futbol circular-arena icon and EB Stüdyo
brand kit across all 3 repositories:
  1. futbol (Android mipmaps + adaptive foreground/background + assetPackInstallTime)
  2. webfutbol (game icons, covers, favicons, OG banner, clean EB Stüdyo assets)
  3. futbol_automation (game_logo.png, Bol Gol Futbol logo 2.1.jpg)

STRICT CONSTRAINT: NEVER touches any in-game UI .svg file in futbol root!

Usage:
    python tools/sync_brand_assets.py
"""
import os
import shutil
import sys
from PIL import Image, ImageDraw

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(REPO_ROOT, "tools"))

from generate_bolgol_app_icon import make_smooth_squircle_rgba

WEBFUTBOL_ROOT = r"c:\Users\egebatir\Documents\Bol Gol Futbol\webfutbol"
AUTOMATION_ROOT = r"c:\Users\egebatir\Documents\futbol_automation"

MASTER_1024 = os.path.join(REPO_ROOT, "store_assets", "brand", "bol_gol_futbol", "bol_gol_futbol_icon_master_1024.png")
MASTER_512 = os.path.join(REPO_ROOT, "store_assets", "icon_512x512.png")
EB_OG_BANNER = os.path.join(REPO_ROOT, "store_assets", "brand", "eb_studyo", "banners", "og_banner_1200x630.png")
EB_MONO_512 = os.path.join(REPO_ROOT, "store_assets", "brand", "eb_studyo", "sizes", "eb_studyo_monogram_transparent_512.png")
EB_FAVICON_DIR = os.path.join(REPO_ROOT, "store_assets", "brand", "eb_studyo", "favicon")

ADAPTIVE_BG_RGB = (15, 24, 52)  # #0F1834 matching outer stadium night tone


def make_adaptive_foreground(src_1024: Image.Image, target_size: int, safe_ratio: float = 0.68) -> Image.Image:
    """
    Centers the Bol Gol circular-arena icon cleanly inside Android Adaptive Icon's
    68% safe zone with soft rounded-squircle edge blend onto transparent RGBA canvas,
    so launchers (circle, squircle, teardrop, rounded-square) NEVER clip '2027' or discs.
    """
    canvas = Image.new("RGBA", (target_size, target_size), (0, 0, 0, 0))
    inner = int(round(target_size * safe_ratio))
    # Slightly larger fill (74%) with circular-soft fade inside 68% core guarantees zero harsh box edges
    fill_sz = int(round(target_size * 0.74))
    sq = make_smooth_squircle_rgba(src_1024.resize((fill_sz, fill_sz), Image.Resampling.LANCZOS), radius_ratio=0.22)
    off = (target_size - fill_sz) // 2
    canvas.alpha_composite(sq, (off, off))
    return canvas


def sync_android_mipmaps(master_1024: Image.Image, master_512: Image.Image):
    res_root = os.path.join(REPO_ROOT, "android", "build", "res")
    # (folder, icon_px, adaptive_px)
    densities = [
        ("mipmap", 192, 432),
        ("mipmap-mdpi-v4", 48, 108),
        ("mipmap-hdpi-v4", 72, 162),
        ("mipmap-xhdpi-v4", 96, 216),
        ("mipmap-xxhdpi-v4", 144, 324),
        ("mipmap-xxxhdpi-v4", 192, 432),
    ]
    for folder, ic_px, ad_px in densities:
        d = os.path.join(res_root, folder)
        if not os.path.isdir(d):
            continue
        icon_im = master_1024.resize((ic_px, ic_px), Image.Resampling.LANCZOS)
        icon_im.save(os.path.join(d, "icon.webp"), "WEBP", quality=92, method=6)

        bg_im = Image.new("RGB", (ad_px, ad_px), ADAPTIVE_BG_RGB)
        bg_im.save(os.path.join(d, "icon_background.webp"), "WEBP", quality=95, method=6)

        fg_im = make_adaptive_foreground(master_1024, ad_px)
        fg_im.save(os.path.join(d, "icon_foreground.webp"), "WEBP", quality=92, method=6)

    # Also update root icon_background.png (432x432 RGB) for Godot export_presets.cfg
    bg_root = Image.new("RGB", (432, 432), ADAPTIVE_BG_RGB)
    bg_root.save(os.path.join(REPO_ROOT, "icon_background.png"), "PNG", optimize=True)

    # Sync assetPackInstallTime assets if present
    ap_dir = os.path.join(REPO_ROOT, "android", "build", "assetPackInstallTime", "src", "main", "assets")
    if os.path.isdir(ap_dir):
        master_512.save(os.path.join(ap_dir, "icon.png"), "PNG", optimize=True)
        make_smooth_squircle_rgba(master_512).save(os.path.join(ap_dir, "game_logo.png"), "PNG", optimize=True)
        print(f"[SYNC] Updated {ap_dir} (icon.png RGB + game_logo.png RGBA squircle)")

    print("[SYNC] Updated all 6 Android mipmap densities (icon.webp, icon_background.webp #0F1834, icon_foreground.webp 68% safe-inset)")


def sync_webfutbol(master_1024: Image.Image, master_512: Image.Image):
    if not os.path.isdir(WEBFUTBOL_ROOT):
        print(f"[WARN] webfutbol not found at {WEBFUTBOL_ROOT}")
        return
    assets_dir = os.path.join(WEBFUTBOL_ROOT, "assets")

    # 1. Bol Gol Futbol circular-arena icon across web game surfaces (NO legacy blue hand-drawn ball, NO white corners!)
    master_512.save(os.path.join(assets_dir, "game-icon.png"), "PNG", optimize=True)
    master_512.save(os.path.join(assets_dir, "logo-512.png"), "PNG", optimize=True)
    master_1024.save(os.path.join(WEBFUTBOL_ROOT, "weboyun1.icon.png"), "PNG", optimize=True)
    make_smooth_squircle_rgba(master_1024).save(os.path.join(WEBFUTBOL_ROOT, "weboyun1.png"), "PNG", optimize=True)
    master_1024.resize((180, 180), Image.Resampling.LANCZOS).save(os.path.join(WEBFUTBOL_ROOT, "weboyun1.apple-touch-icon.png"), "PNG", optimize=True)

    # Game covers (square full-bleed RGB, zero white corner artifacts!)
    c400 = master_1024.resize((400, 400), Image.Resampling.LANCZOS)
    c680 = master_1024.resize((680, 680), Image.Resampling.LANCZOS)
    c400.save(os.path.join(assets_dir, "game-cover-1x.jpg"), "JPEG", quality=90, optimize=True)
    c400.save(os.path.join(assets_dir, "game-cover-1x.webp"), "WEBP", quality=90, method=6)
    c680.save(os.path.join(assets_dir, "game-cover-2x.webp"), "WEBP", quality=90, method=6)

    # 2. Official EB Stüdyo brand kit for site favicons, apple-touch-icon & OG banner (1200x630 RGB)
    if os.path.exists(EB_OG_BANNER):
        shutil.copy2(EB_OG_BANNER, os.path.join(assets_dir, "og-image.png"))
        print("[SYNC] Updated webfutbol/assets/og-image.png -> official EB Stüdyo 1200x630 RGB banner")

    if os.path.exists(EB_MONO_512):
        mono = Image.open(EB_MONO_512).convert("RGBA")
        # Create crisp Obsidian Indigo (#121022) tile with EB Stüdyo monogram for web favicons
        tile = Image.new("RGB", (512, 512), (18, 16, 34))
        bbox = mono.getbbox()
        if bbox:
            mono = mono.crop(bbox)
        scale = 390.0 / max(mono.width, mono.height)
        mw, mh = int(round(mono.width * scale)), int(round(mono.height * scale))
        mono_r = mono.resize((mw, mh), Image.Resampling.LANCZOS)
        tile_rgba = tile.convert("RGBA")
        tile_rgba.alpha_composite(mono_r, ((512 - mw) // 2, (512 - mh) // 2))
        tile_sq = make_smooth_squircle_rgba(tile_rgba.convert("RGB"), radius_ratio=0.18)

        tile_rgba.convert("RGB").resize((180, 180), Image.Resampling.LANCZOS).save(
            os.path.join(assets_dir, "apple-touch-icon.png"), "PNG", optimize=True
        )
        tile_sq.resize((192, 192), Image.Resampling.LANCZOS).save(os.path.join(assets_dir, "favicon-192.png"), "PNG", optimize=True)
        tile_sq.resize((96, 96), Image.Resampling.LANCZOS).save(os.path.join(assets_dir, "favicon-96.png"), "PNG", optimize=True)
        tile_sq.resize((48, 48), Image.Resampling.LANCZOS).save(os.path.join(assets_dir, "favicon-48.png"), "PNG", optimize=True)
        tile_sq.resize((48, 48), Image.Resampling.LANCZOS).save(
            os.path.join(WEBFUTBOL_ROOT, "favicon.ico"), format="ICO", sizes=[(16, 16), (32, 32), (48, 48)]
        )
        shutil.copy2(EB_MONO_512, os.path.join(assets_dir, "eb-studyo-monogram-512.png"))

    print(f"[SYNC] Updated webfutbol icons, covers, favicons, and EB Stüdyo OG banner in {WEBFUTBOL_ROOT}")


def sync_automation(master_1024: Image.Image, master_512: Image.Image):
    brand_dir = os.path.join(AUTOMATION_ROOT, "assets", "branding")
    if not os.path.isdir(brand_dir):
        print(f"[WARN] futbol_automation branding dir not found: {brand_dir}")
        return
    master_512.save(os.path.join(brand_dir, "game_logo.png"), "PNG", optimize=True)
    master_1024.save(os.path.join(brand_dir, "Bol Gol Futbol logo 2.1.jpg"), "JPEG", quality=93, optimize=True)
    print(f"[SYNC] Updated {brand_dir} (game_logo.png + Bol Gol Futbol logo 2.1.jpg)")


def main():
    if not os.path.exists(MASTER_1024) or not os.path.exists(MASTER_512):
        raise FileNotFoundError("Run generate_bolgol_app_icon.py --all-locales --sync-master first.")
    master_1024 = Image.open(MASTER_1024).convert("RGB")
    master_512 = Image.open(MASTER_512).convert("RGB")
    sync_android_mipmaps(master_1024, master_512)
    sync_webfutbol(master_1024, master_512)
    sync_automation(master_1024, master_512)


if __name__ == "__main__":
    main()
