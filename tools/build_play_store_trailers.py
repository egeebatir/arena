"""
Official 30-Second 16:9 1080p60 Google Play Store Gameplay Trailer Builder & Uploader
Builds sound-off-first, policy-compliant gameplay trailers for Bol Gol Futbol:
  - TR Trailer (tr-TR, az-AZ) -> @EB_Studyoo
  - EN Global Trailer (all 22 global locales) -> @EB_Studioo

Uses verified 1920x1080 60fps Godot gameplay clips from youtube_showcase_en/assets/godot/,
high-contrast broadcast lower-third captions (rendered via Pillow PNG overlays),
authentic Bol Gol stadium audio + game music bed normalized to -14 LUFS, and a crisp
3-second Bol Gol Futbol + EB Stüdyo end card.

Usage:
    python tools/build_play_store_trailers.py
    python tools/build_play_store_trailers.py --upload
"""
from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
import tempfile
from PIL import Image, ImageDraw, ImageFilter, ImageFont

FUTBOL_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AUTO_ROOT = r"c:\Users\egebatir\Documents\futbol_automation"
CLIPS_DIR = os.path.join(AUTO_ROOT, "output", "youtube_showcase_en", "assets", "godot")
AUDIO_BED = os.path.join(AUTO_ROOT, "output", "youtube_showcase_en", "assets", "audio", "music_act1_hook_game.wav")
OUT_DIR = os.path.join(FUTBOL_ROOT, "store_assets", "play_console_growth_pack", "trailers")
RECEIPT_PATH = os.path.join(OUT_DIR, "trailer_receipts.json")

TEKO_BOLD = os.path.join(FUTBOL_ROOT, "Teko-Bold.ttf")
SEGOE_BOLD = r"C:\Windows\Fonts\segoeuib.ttf"
ICON_PATH = os.path.join(FUTBOL_ROOT, "store_assets", "icon_512x512.png")
EB_LOGO = os.path.join(FUTBOL_ROOT, "store_assets", "brand", "eb_studyo", "master", "eb_studyo_horizontal_transparent.png")

sys.path.insert(0, AUTO_ROOT)
from src.editor.ffmpeg_utils import find_ffmpeg


def _load_font(path: str, size: int) -> ImageFont.FreeTypeFont:
    if os.path.exists(path):
        return ImageFont.truetype(path, size)
    return ImageFont.truetype(SEGOE_BOLD, size)


def make_lower_third_overlay(headline: str, subline: str, accent_rgb: tuple, out_png: str) -> None:
    """Create a crisp, policy-compliant 1920x1080 transparent PNG lower-third banner."""
    W, H = 1920, 1080
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Bottom subtle broadcast gradient for instant sound-off readability
    for y in range(H - 220, H):
        a = int(195 * ((y - (H - 220)) / 220.0) ** 1.35)
        draw.line([(0, y), (W, y)], fill=(8, 16, 32, a))

    # Crisp centered lower-third pill (stays clean of YouTube controls and Play edges)
    pill_w, pill_h = 1140, 114
    px = (W - pill_w) // 2
    py = H - 156

    draw.rounded_rectangle(
        [px, py, px + pill_w, py + pill_h],
        radius=20,
        fill=(10, 22, 40, 228),
        outline=(*accent_rgb, 240),
        width=3,
    )
    # Left accent bar
    draw.rounded_rectangle(
        [px + 14, py + 16, px + 26, py + pill_h - 16],
        radius=6,
        fill=(*accent_rgb, 255),
    )

    h_font = _load_font(SEGOE_BOLD, 42)
    s_font = _load_font(SEGOE_BOLD, 24)

    hb = draw.textbbox((0, 0), headline, font=h_font)
    sb = draw.textbbox((0, 0), subline, font=s_font)
    hx = px + 48
    hy = py + 15 - hb[1]
    sy = py + 71 - sb[1]

    draw.text((hx, hy + 2), headline, font=h_font, fill=(0, 0, 0, 180))
    draw.text((hx, hy), headline, font=h_font, fill=(245, 243, 234, 255))
    draw.text((hx, sy), subline, font=s_font, fill=(188, 226, 255, 245))

    img.save(out_png, "PNG")


def make_end_card(lang: str, out_png: str) -> None:
    """Create a 1920x1080 24-bit RGB studio end card (clean branding, zero prohibited CTA spam)."""
    W, H = 1920, 1080
    # Radial stadium night gradient (#10383E -> #0F1834)
    import numpy as np

    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    dist = np.sqrt(((xx - W * 0.5) / (W * 0.55)) ** 2 + ((yy - H * 0.45) / (H * 0.65)) ** 2)
    t = np.clip(dist, 0.0, 1.0)
    bg = (
        np.array([16.0, 62.0, 68.0], dtype=np.float32) * (1.0 - t[:, :, None])
        + np.array([13.0, 21.0, 44.0], dtype=np.float32) * t[:, :, None]
    )
    canvas = Image.fromarray(np.clip(bg, 0, 255).astype(np.uint8), mode="RGB").convert("RGBA")
    draw = ImageDraw.Draw(canvas)

    # Subtle pitch center circle lines (properly alpha-composited so never harsh behind typography)
    bg_marks = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    bm_draw = ImageDraw.Draw(bg_marks)
    bm_draw.ellipse([W // 2 - 280, H // 2 - 280, W // 2 + 280, H // 2 + 280], outline=(188, 226, 255, 24), width=4)
    bm_draw.line([(W // 2, 0), (W // 2, H)], fill=(188, 226, 255, 16), width=3)
    canvas.alpha_composite(bg_marks)
    draw = ImageDraw.Draw(canvas)

    # App icon squircle center-top
    if os.path.exists(ICON_PATH):
        icon = Image.open(ICON_PATH).convert("RGB").resize((280, 280), Image.Resampling.LANCZOS)
        mask = Image.new("L", (280, 280), 0)
        ImageDraw.Draw(mask).rounded_rectangle([0, 0, 279, 279], radius=58, fill=255)
        icon_rgba = icon.convert("RGBA")
        icon_rgba.putalpha(mask)
        shadow = Image.new("RGBA", (320, 320), (0, 0, 0, 0))
        ImageDraw.Draw(shadow).rounded_rectangle([20, 24, 300, 304], radius=58, fill=(0, 0, 0, 170))
        shadow = shadow.filter(ImageFilter.GaussianBlur(radius=14))
        ix = (W - 280) // 2
        iy = 148
        canvas.alpha_composite(shadow, (ix - 20, iy - 16))
        canvas.alpha_composite(icon_rgba, (ix, iy))

    title_font = _load_font(TEKO_BOLD, 168)
    sub_font = _load_font(SEGOE_BOLD, 38)
    pill_font = _load_font(SEGOE_BOLD, 30)

    title_txt = "BOL GOL FUTBOL"
    sub_txt = (
        "232 KULÜP  •  46 MİLLİ TAKIM  •  2D FİZİK ARENASI"
        if lang == "tr"
        else "232 CLUBS  •  46 NATIONAL TEAMS  •  2D PHYSICS ARENA"
    )
    pill_txt = "Google Play  •  ebstudyo.com"

    tb = draw.textbbox((0, 0), title_txt, font=title_font)
    tx = (W - (tb[2] - tb[0])) // 2 - tb[0]
    ty = 456 - tb[1]
    draw.text((tx, ty + 8), title_txt, font=title_font, fill=(6, 12, 24, 210))
    draw.text((tx, ty), title_txt, font=title_font, fill=(247, 195, 95, 255))

    sb = draw.textbbox((0, 0), sub_txt, font=sub_font)
    sx = (W - (sb[2] - sb[0])) // 2 - sb[0]
    sy = 642 - sb[1]
    draw.text((sx, sy), sub_txt, font=sub_font, fill=(245, 243, 234, 245))

    pb = draw.textbbox((0, 0), pill_txt, font=pill_font)
    pw = (pb[2] - pb[0]) + 84
    ph = 66
    px = (W - pw) // 2
    py = 738
    draw.rounded_rectangle([px, py, px + pw, py + ph], radius=33, fill=(18, 92, 62, 235), outline=(74, 222, 128, 255), width=3)
    draw.text((px + 42 - pb[0], py + (ph - (pb[3] - pb[1])) // 2 - pb[1]), pill_txt, font=pill_font, fill=(255, 255, 255, 255))

    if os.path.exists(EB_LOGO):
        eb = Image.open(EB_LOGO).convert("RGBA")
        bb = eb.getbbox()
        if bb:
            eb = eb.crop(bb)
        scale = 260 / eb.width
        eb = eb.resize((int(eb.width * scale), int(eb.height * scale)), Image.Resampling.LANCZOS)
        canvas.alpha_composite(eb, ((W - eb.width) // 2, 864))

    canvas.convert("RGB").save(out_png, "PNG", optimize=True)


TRAILER_PLANS = {
    "tr": {
        "filename": "bolgol_play_store_trailer_tr_1080p60.mp4",
        "yt_channel": "tr",
        "yt_title": "Bol Gol Futbol - Resmi 2D Fizik Futbol Oyunu Tanıtımı (Google Play)",
        "yt_desc": (
            "Bol Gol Futbol: Gerçek 2D elastik fizik motoruyla çalışan, internetsiz dairesel arena futbol oyunu.\n\n"
            "Google Play Store: https://play.google.com/store/apps/details?id=com.ebstudyo.bolgol\n"
            "Web Simülatör ve Liderlik Tablosu: https://ebstudyo.com\n\n"
            "232 kulüp, 8 dünya ligi, 46 milli takım, dönen kale, sarı/kırmızı kartlar ve 3 saniyelik Penaltı Bonusu. "
            "EB Stüdyo tarafından Godot Engine ile geliştirilmiştir.\n\n"
            "#BolGolFutbol #FutbolOyunu #2DFizik #GooglePlay"
        ),
        "yt_tags": [
            "Bol Gol Futbol", "futbol oyunu", "internetsiz futbol oyunu",
            "2D fizik futbol", "maç simülatörü", "Google Play", "EB Stüdyo", "Godot Engine",
        ],
        "beats": [
            ("clip_06_physics_old_vs_new_new.mp4", 0.0, 4.5, "GERÇEK 2D FİZİK FUTBOL ARENASI", "Senaryosuz çarpışmalar, her saniye gol heyecanı", (74, 222, 128)),
            ("clip_01_cold_open_derby.mp4", 22.8, 4.5, "232 KULÜP VE 8 DÜNYA LİGİ", "Süper Lig ve Avrupa devleriyle anında derbi kur", (247, 195, 95)),
            ("clip_02_action_cards_penalty.mp4", 11.5, 4.5, "PENALTI BONUSU VE KARTLAR", "Hızlanan toplar, genişleyen dönen kale ve geri dönüşler", (188, 226, 255)),
            ("clip_04_arena_volcano_lava.mp4", 0.6, 4.5, "46 MİLLİ TAKIM VE ÖZEL ARENALAR", "Volkan, Neon, Buz ve Retro temalarıyla kendi stadyumun", (247, 195, 95)),
            ("clip_03_arena_cyber_neon.mp4", 0.8, 4.5, "%100 İNTERNETSİZ OYNA", "36 saniyelik hızlı maçlar, Wi-Fi veya mobil veri gerekmez", (74, 222, 128)),
            ("clip_07_outro_derby.mp4", 1.4, 4.5, "KÜRESEL KULÜP LİDERLİK TABLOSU", "Kaptanını adlandır, gollerini ebstudyo.com zirvesine taşı", (188, 226, 255)),
        ],
    },
    "en": {
        "filename": "bolgol_play_store_trailer_en_1080p60.mp4",
        "yt_channel": "en",
        "yt_title": "Bol Gol Futbol - Official 2D Physics Football Game Trailer (Google Play)",
        "yt_desc": (
            "Bol Gol Futbol: Fast, offline 2D elastic physics circular-arena football & soccer match simulator.\n\n"
            "Google Play Store: https://play.google.com/store/apps/details?id=com.ebstudyo.bolgol\n"
            "Browser Simulator & Global Leaderboard: https://ebstudyo.com\n\n"
            "232 clubs across 8 world leagues, 46 national teams, rotating goals, yellow & red cards, and a 3-second Penalty Bonus. "
            "Built with Godot Engine by indie studio EB Studio.\n\n"
            "#BolGolFutbol #FootballGame #SoccerSim #GooglePlay"
        ),
        "yt_tags": [
            "Bol Gol Futbol", "football game", "offline soccer game",
            "2D physics football", "match simulator", "Google Play", "EB Studio", "Godot Engine",
        ],
        "beats": [
            ("clip_07_outro_derby.mp4", 1.4, 4.5, "REAL 2D PHYSICS FOOTBALL ARENA", "Unscripted elastic collisions & instant derby goals", (247, 195, 95)),
            ("clip_02_action_cards_penalty.mp4", 11.5, 4.5, "PENALTY BONUS & ROTATING GOALS", "Yellow & red cards, speed boosts and late comebacks", (188, 226, 255)),
            ("clip_01_cold_open_derby.mp4", 22.8, 4.5, "232 CLUBS & 8 WORLD LEAGUES", "Simulate any dream rivalry in 36-second matches", (74, 222, 128)),
            ("clip_05_arena_retro_vintage.mp4", 0.6, 4.5, "46 NATIONAL TEAMS & CUSTOM ARENAS", "Unlock Lava, Cyber Neon, Ice and Retro stadium themes", (247, 195, 95)),
            ("clip_03_arena_cyber_neon.mp4", 0.8, 4.5, "PLAY 100% OFFLINE ANYTIME", "Instant one-hand portrait play with zero Wi-Fi needed", (74, 222, 128)),
            ("clip_04_arena_volcano_lava.mp4", 0.6, 4.5, "GLOBAL CLUB LEADERBOARD", "Name your captain & sync club goals at ebstudyo.com", (188, 226, 255)),
        ],
    },
}


def build_trailer(lang: str) -> str:
    ffmpeg = find_ffmpeg()
    plan = TRAILER_PLANS[lang]
    os.makedirs(OUT_DIR, exist_ok=True)
    out_mp4 = os.path.join(OUT_DIR, plan["filename"])

    with tempfile.TemporaryDirectory() as td:
        seg_files = []
        for idx, (clip_name, start_s, dur_s, headline, subline, accent) in enumerate(plan["beats"]):
            clip_path = os.path.join(CLIPS_DIR, clip_name)
            if not os.path.isfile(clip_path):
                raise FileNotFoundError(f"Missing 16:9 gameplay clip: {clip_path}")
            ov_png = os.path.join(td, f"ov_{idx}.png")
            make_lower_third_overlay(headline, subline, accent, ov_png)
            seg_mp4 = os.path.join(td, f"seg_{idx}.mp4")

            vf = (
                f"[0:v]scale=1920:1080:force_original_aspect_ratio=decrease,"
                f"pad=1920:1080:(ow-iw)/2:(oh-ih)/2,setsar=1,fps=60[base];"
                f"[1:v]format=rgba,fade=t=in:st=0.15:d=0.25:alpha=1,fade=t=out:st={dur_s - 0.35:.2f}:d=0.25:alpha=1[ov];"
                f"[base][ov]overlay=0:0:shortest=1[vout]"
            )
            cmd = [
                ffmpeg, "-y",
                "-ss", f"{start_s:.2f}", "-t", f"{dur_s:.2f}", "-i", clip_path,
                "-loop", "1", "-t", f"{dur_s:.2f}", "-i", ov_png,
                "-filter_complex", vf,
                "-map", "[vout]", "-map", "0:a?",
                "-c:v", "libx264", "-preset", "medium", "-crf", "18", "-pix_fmt", "yuv420p",
                "-r", "60", "-c:a", "aac", "-ar", "48000", "-ac", "2", "-b:a", "192k",
                "-shortest", seg_mp4,
            ]
            subprocess.run(cmd, check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
            seg_files.append(seg_mp4)

        # 3.0s crisp branded end card
        end_png = os.path.join(td, "end_card.png")
        make_end_card(lang, end_png)
        end_mp4 = os.path.join(td, "seg_end.mp4")
        subprocess.run(
            [
                ffmpeg, "-y",
                "-loop", "1", "-t", "3.0", "-i", end_png,
                "-f", "lavfi", "-t", "3.0", "-i", "anullsrc=r=48000:cl=stereo",
                "-vf", "fade=t=in:st=0:d=0.25,fade=t=out:st=2.65:d=0.35,setsar=1,fps=60",
                "-c:v", "libx264", "-preset", "medium", "-crf", "18", "-pix_fmt", "yuv420p",
                "-c:a", "aac", "-ar", "48000", "-ac", "2", "-b:a", "192k",
                "-shortest", end_mp4,
            ],
            check=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
        )
        seg_files.append(end_mp4)

        concat_txt = os.path.join(td, "concat.txt")
        with open(concat_txt, "w", encoding="utf-8") as f:
            for sf in seg_files:
                f.write("file '" + sf.replace("\\", "/") + "'\n")

        raw_concat = os.path.join(td, "raw_concat.mp4")
        subprocess.run(
            [
                ffmpeg, "-y", "-f", "concat", "-safe", "0", "-i", concat_txt,
                "-c:v", "libx264", "-preset", "medium", "-crf", "18", "-pix_fmt", "yuv420p",
                "-c:a", "aac", "-ar", "48000", "-ac", "2", "-b:a", "256k",
                raw_concat,
            ],
            check=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
        )

        # Mix upbeat game music bed underneath authentic gameplay SFX and loudnorm to -14 LUFS
        if os.path.isfile(AUDIO_BED):
            subprocess.run(
                [
                    ffmpeg, "-y",
                    "-i", raw_concat,
                    "-stream_loop", "-1", "-t", "30.0", "-i", AUDIO_BED,
                    "-filter_complex",
                    "[0:a]volume=0.85[sfx];[1:a]volume=0.32,afade=t=in:st=0:d=0.3,afade=t=out:st=28.2:d=1.8[bgm];"
                    "[sfx][bgm]amix=inputs=2:duration=first:dropout_transition=2,loudnorm=I=-14:TP=-1.5:LRA=9[aout]",
                    "-map", "0:v", "-map", "[aout]",
                    "-c:v", "copy", "-c:a", "aac", "-ar", "48000", "-ac", "2", "-b:a", "256k",
                    "-movflags", "+faststart",
                    out_mp4,
                ],
                check=True,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
            )
        else:
            subprocess.run([ffmpeg, "-y", "-i", raw_concat, "-c", "copy", "-movflags", "+faststart", out_mp4], check=True)

        # Export verification keyframes at 1.0s, 12.0s, 28.5s for visual QA
        verify_dir = os.path.join(OUT_DIR, "verify")
        os.makedirs(verify_dir, exist_ok=True)
        for label, ts in [("01_hook", "1.0"), ("02_mid", "12.0"), ("03_endcard", "28.5")]:
            vframe = os.path.join(verify_dir, f"trailer_{lang}_{label}.png")
            subprocess.run(
                [ffmpeg, "-y", "-ss", ts, "-i", out_mp4, "-frames:v", "1", vframe],
                check=True,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
            )

    sz_mb = os.path.getsize(out_mp4) / (1024 * 1024)
    print(f"[Trailer {lang.upper()}] Built 30.0s 1920x1080 60fps -> {out_mp4} ({sz_mb:.2f} MB)")
    return out_mp4


def upload_trailer_to_youtube(lang: str, video_path: str) -> dict:
    from google.auth.transport.requests import Request
    from google.oauth2.credentials import Credentials
    from googleapiclient.discovery import build
    from googleapiclient.http import MediaFileUpload

    plan = TRAILER_PLANS[lang]
    token_file = os.path.join(AUTO_ROOT, "config", f"youtube_token_{plan['yt_channel']}.json")
    if not os.path.isfile(token_file):
        raise FileNotFoundError(f"YouTube OAuth token missing: {token_file}")

    creds = Credentials.from_authorized_user_file(token_file)
    if creds.expired and creds.refresh_token:
        creds.refresh(Request())
        with open(token_file, "w", encoding="utf-8") as f:
            f.write(creds.to_json())

    yt = build("youtube", "v3", credentials=creds, cache_discovery=False)
    body = {
        "snippet": {
            "title": plan["yt_title"],
            "description": plan["yt_desc"],
            "tags": plan["yt_tags"],
            "categoryId": "20",  # Gaming
            "defaultLanguage": "tr" if lang == "tr" else "en",
        },
        "status": {
            "privacyStatus": "public",
            "selfDeclaredMadeForKids": False,
            "embeddable": True,
        },
    }
    media = MediaFileUpload(video_path, mimetype="video/mp4", resumable=True, chunksize=8 * 1024 * 1024)
    req = yt.videos().insert(part="snippet,status", body=body, media_body=media)
    resp = None
    while resp is None:
        _, resp = req.next_chunk()
    vid = resp["id"]
    url = f"https://www.youtube.com/watch?v={vid}"
    print(f"[YouTube {lang.upper()}] Uploaded 16:9 Play Store Trailer -> {url}")
    return {"video_id": vid, "url": url, "title": plan["yt_title"], "channel": plan["yt_channel"]}


def main():
    parser = argparse.ArgumentParser(description="Build & upload 30s 16:9 Google Play Store gameplay trailers.")
    parser.add_argument("--upload", action="store_true", help="Upload built trailers to YouTube (@EB_Studyoo / @EB_Studioo)")
    args = parser.parse_args()

    receipts = {}
    if os.path.isfile(RECEIPT_PATH):
        with open(RECEIPT_PATH, "r", encoding="utf-8") as f:
            receipts = json.load(f)

    for lang in ("tr", "en"):
        mp4 = build_trailer(lang)
        receipts.setdefault(lang, {})
        receipts[lang]["local_mp4"] = mp4
        if args.upload and not receipts[lang].get("video_id"):
            info = upload_trailer_to_youtube(lang, mp4)
            receipts[lang].update(info)

    with open(RECEIPT_PATH, "w", encoding="utf-8") as f:
        json.dump(receipts, f, indent=2, ensure_ascii=False)
    print(f"[Saved] {RECEIPT_PATH}")


if __name__ == "__main__":
    main()
