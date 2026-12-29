"""
Bol Gol Futbol - Studio-Grade Localized Google Play Feature Graphic Generator (1024x500 RGB)

Uses the exact 2x supersampled stadium rendering engine from generate_bolgol_app_icon.py:
- Left Zone (X: 36..415 @1024): Authentic circular striped emerald pitch, curved white goal net,
  and each locale's matching regional derby crest-balls colliding with organic tangent VFX.
- Center Zone (X: 425..598 @1024): Calm atmospheric midfield night turf 100% clear of text/logos
  so Google Play's translucent YouTube Play Button frames cleanly dead-center.
- Right Zone (X: 605..978 @1024): Bold Teko-Bold 'BOL GOL FUTBOL' wordmark (Chalk Cream + Matchday Gold),
  concise localized 2D Physics tagline (native Edge RTL for Arabic 'ar'), and official transparent
  EB Stüdyo brand badge (always 'EB Stüdyo' universally).

Also generates:
- store_assets/feature_graphic_1024x500.png (default TR master)
- webfutbol/assets/feature-graphic.png (default web feature graphic)
- store_assets/itchio_build/itchio_cover_630x500.png (bespoke 630x500 RGB cover)

Usage:
    python tools/generate_feature_graphics.py
"""
import math
import os
import sys
import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(REPO_ROOT, "tools"))

from generate_bolgol_app_icon import (
    LOCALE_DERBIES,
    TEKO_BOLD,
    draw_organic_collision_vfx,
    draw_real_game_goal_net,
    draw_tapered_trail,
    make_team_disc,
)
from rtl_text_renderer import render_rtl_text_block, render_script_text_block

OUT_LOCALIZED_DIR = os.path.join(REPO_ROOT, "store_assets", "feature_graphics_localized")
EB_HORIZ_LOGO = os.path.join(
    REPO_ROOT, "store_assets", "brand", "eb_studyo", "master", "eb_studyo_horizontal_transparent.png"
)
WEBFUTBOL_FEATURE = r"c:\Users\egebatir\Documents\Bol Gol Futbol\webfutbol\assets\feature-graphic.png"
ITCHIO_COVER = os.path.join(REPO_ROOT, "store_assets", "itchio_build", "itchio_cover_630x500.png")

SUB_FONT_CANDIDATES = [
    r"C:\Windows\Fonts\segoeuib.ttf",
    r"C:\Windows\Fonts\arialbd.ttf",
    os.path.join(REPO_ROOT, "Teko-SemiBold.ttf"),
]

# Concise localized taglines (zero banned CTA / #1 / Free badges)
FEATURE_TAGLINES = {
    "tr-TR": "2D FİZİK ARENASI",
    "en-US": "2D PHYSICS SOCCER",
    "en-GB": "2D PHYSICS FOOTBALL",
    "en-IN": "2D PHYSICS FOOTBALL",
    "es-ES": "ARENA DE FÍSICA 2D",
    "es-419": "ARENA DE FÍSICA 2D",
    "es-US": "ARENA DE FÚTBOL 2D",
    "pt-BR": "ARENA DE FÍSICA 2D",
    "pt-PT": "ARENA DE FÍSICA 2D",
    "it-IT": "ARENA FISICA 2D",
    "de-DE": "2D PHYSIK-ARENA",
    "fr-FR": "ARÈNE PHYSIQUE 2D",
    "id": "ARENA FISIKA 2D",
    "ar": "ساحة الفيزياء 2D",
    "nl-NL": "2D FYSICA-ARENA",
    "ru-RU": "2D ФИЗИЧЕСКАЯ АРЕНА",
    "az-AZ": "2D FİZİKA ARENASI",
    "pl-PL": "ARENA FIZYKI 2D",
    "vi": "ĐẤU TRƯỜNG VẬT LÝ 2D",
    "th": "อารีน่าฟุตบอลฟิสิกส์ 2D",
    "hi-IN": "2D फिजिक्स फुटबॉल एरीना",
    "ms": "ARENA BOLA FIZIK 2D",
    "ja-JP": "2D物理サッカーアリーナ",
    "ko-KR": "2D 물리 축구 아레나",
    "uz": "2D FIZIKA ARENASI",
}

COMPLEX_SCRIPT_LOCALES = {"ar", "hi-IN", "th", "ja-JP", "ko-KR", "vi", "az-AZ", "pl-PL"}


def load_font(candidates, size):
    for p in candidates:
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def build_wide_stadium_bg(w: int, h: int, cx: float, cy: float, R: float) -> np.ndarray:
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    dist_c = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)
    t = np.clip((dist_c - R) / (w * 0.55), 0.0, 1.0)
    # Match official Bol Gol icon palette (#10383E -> #0F1834)
    bg = (
        np.array([16.0, 56.0, 62.0], dtype=np.float32) * (1.0 - t[:, :, None])
        + np.array([15.0, 24.0, 52.0], dtype=np.float32) * t[:, :, None]
    )

    # Soft stadium rim halo around left circular arena
    rim_halo = np.exp(-((dist_c - R) / 115.0) ** 2)
    bg[:, :, 0] += rim_halo * 20.0
    bg[:, :, 1] += rim_halo * 64.0
    bg[:, :, 2] += rim_halo * 72.0

    # Subtle floodlight sweep from top-right & top-left
    beam_r = np.exp(-(((xx - w * 0.88) * 0.52 + (yy - h * 0.08) * 0.85) / 360.0) ** 2) * 0.30
    beam_l = np.exp(-(((xx - w * 0.14) * 0.58 - (yy - h * 0.08) * 0.80) / 340.0) ** 2) * 0.24
    bg[:, :, 0] += (beam_r + beam_l) * 34.0
    bg[:, :, 1] += (beam_r + beam_l) * 86.0
    bg[:, :, 2] += (beam_r + beam_l) * 116.0

    # Right-side subtle dark readability vignette behind typography
    right_vig = np.clip((xx - w * 0.56) / (w * 0.44), 0.0, 1.0)
    bg *= (1.0 - 0.18 * right_vig[:, :, None])

    return np.clip(bg, 0, 255)


def draw_eb_badge(canvas: Image.Image, target_w: int, right_x: int, bottom_y: int):
    if not os.path.exists(EB_HORIZ_LOGO):
        return
    logo = Image.open(EB_HORIZ_LOGO).convert("RGBA")
    bbox = logo.getbbox()
    if bbox:
        logo = logo.crop(bbox)
    scale = target_w / logo.width
    nw, nh = int(round(logo.width * scale)), int(round(logo.height * scale))
    logo = logo.resize((nw, nh), Image.Resampling.LANCZOS)

    # Subtle soft dark shadow for high legibility on stadium navy
    shadow = Image.new("RGBA", (nw + 24, nh + 24), (0, 0, 0, 0))
    sh_alpha = logo.split()[3]
    shadow.paste(Image.new("RGBA", (nw, nh), (6, 10, 22, 160)), (12, 16), sh_alpha)
    shadow = shadow.filter(ImageFilter.GaussianBlur(radius=8))

    lx = right_x - nw
    ly = bottom_y - nh
    canvas.alpha_composite(shadow, (lx - 12, ly - 12))
    canvas.alpha_composite(logo, (lx, ly))


def render_feature_graphic(locale: str) -> Image.Image:
    W, H = 2048, 1000  # 2x supersampling -> 1024x500 RGB
    cfg = LOCALE_DERBIES[locale]
    tagline = FEATURE_TAGLINES[locale]

    # Left Arena Geometry: stays inside X: 52..780 (26..390 @1024) with generous top/bottom margin, leaving Center X: 850..1196 100% clear!
    cx, cy, R = 418.0, 482.0, 344.0
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    dist_c = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)

    outer_arr = build_wide_stadium_bg(W, H, cx, cy, R)

    # Real striped emerald turf inside circular arena
    stripe_idx = np.floor((yy - cy) / 96.0).astype(np.int32) % 2
    pitch_arr = np.where(
        stripe_idx[:, :, None] == 0,
        np.array([22.0, 128.0, 68.0], dtype=np.float32),
        np.array([31.0, 156.0, 84.0], dtype=np.float32),
    )
    spot = np.exp(-(((xx - cx * 1.05) / (R * 1.25)) ** 2 + ((yy - cy * 0.94) / (R * 1.25)) ** 2) * 1.25)
    pitch_arr = np.clip(pitch_arr * (0.80 + 0.34 * spot[:, :, None]), 0, 255)

    in_alpha = np.clip((R - dist_c) / 2.5 + 0.5, 0.0, 1.0)[:, :, None]
    comp_arr = outer_arr * (1.0 - in_alpha) + pitch_arr * in_alpha
    comp_arr += np.random.default_rng(707).normal(0.0, 1.6, size=(H, W, 1)).astype(np.float32)
    canvas = Image.fromarray(np.clip(comp_arr, 0, 255).astype(np.uint8), mode="RGB").convert("RGBA")

    # Subtle ambient midfield chalk arc in center zone (calm background behind Play button)
    ambient = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    adraw = ImageDraw.Draw(ambient)
    adraw.line([(W // 2, 0), (W // 2, H)], fill=(188, 226, 255, 16), width=4)
    adraw.ellipse([W // 2 - 210, H // 2 - 210, W // 2 + 210, H // 2 + 210], outline=(188, 226, 255, 22), width=5)
    # Subtle diagonal tactical accents on right half
    adraw.line([(1190, 96), (1960, 96)], fill=(188, 226, 255, 26), width=3)
    adraw.line([(1190, 904), (1960, 904)], fill=(188, 226, 255, 26), width=3)
    canvas.alpha_composite(ambient)

    # Pitch markings inside left circular arena
    marks = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    mdraw = ImageDraw.Draw(marks)
    mdraw.line([(cx - R, cy), (cx + R, cy)], fill=(240, 252, 248, 175), width=10)
    cr = int(R * 0.33)
    mdraw.ellipse([cx - cr, cy - cr, cx + cr, cy + cr], outline=(240, 252, 248, 175), width=10)
    mdraw.ellipse([cx - 14, cy - 14, cx + 14, cy + 14], fill=(245, 255, 250, 215))
    pitch_mask = Image.fromarray(np.clip((R - dist_c) * 127.0 + 127.0, 0, 255).astype(np.uint8))
    marks.putalpha(ImageChops.multiply(marks.split()[3], pitch_mask))
    canvas.alpha_composite(marks)

    # Seamless curved white goal net at bottom-right of the left arena (clears bottom bleed & center Play button!)
    draw_real_game_goal_net(
        canvas, cx, cy, R,
        angle_center_deg=48.0, half_span_deg=18.5, depth=98.0,
        frame_width=16, net_width=4,
    )

    # Continuous glowing white circular ring with clean opening for the goal mouth (29.5°..66.5°)
    start_deg = 66.5
    span_deg = 360.0 - 37.0
    arc_pts = [
        (cx + R * math.cos(math.radians(start_deg + span_deg * (i / 360.0))),
         cy + R * math.sin(math.radians(start_deg + span_deg * (i / 360.0))))
        for i in range(361)
    ]
    ring_glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(ring_glow).line(arc_pts, fill=(165, 238, 255, 165), width=32, joint="curve")
    canvas.alpha_composite(ring_glow.filter(ImageFilter.GaussianBlur(radius=14)))
    ring_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(ring_layer).line(arc_pts, fill=(248, 252, 255, 255), width=16, joint="curve")
    canvas.alpha_composite(ring_layer)

    # Clashing derby team discs inside the left circular arena
    disc_r = 140
    left_pos = (int(cx - 110), int(cy + 82))
    right_pos = (int(cx + 100), int(cy - 86))
    lt, rt = cfg["left"], cfg["right"]

    draw_tapered_trail(canvas, (cx - 280, cy + 250), left_pos, disc_r * 0.82, lt["trail_core"], lt["trail_glow"], (24, 52))
    draw_tapered_trail(canvas, (cx + 275, cy - 245), right_pos, disc_r * 0.82, rt["trail_core"], rt["trail_glow"], (52, 24))

    for px, py in (left_pos, right_pos):
        sh = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        ImageDraw.Draw(sh).ellipse(
            [px - disc_r * 0.96, py - disc_r * 0.90 + 22, px + disc_r * 0.96, py + disc_r * 1.00 + 22],
            fill=(6, 14, 18, 175),
        )
        canvas.alpha_composite(sh.filter(ImageFilter.GaussianBlur(radius=22)))

    left_disc = make_team_disc(
        lt["crest"], disc_r, lt["c1"], lt["c2"], lt["rim_outer"], lt["rim_inner"],
        crest_scale=lt["scale"], num_stripes=7, crest_y_shift=lt["y_shift"],
        rim_glow_color=lt["rim_glow"], full_disc_badge=lt["full_badge"],
    )
    right_disc = make_team_disc(
        rt["crest"], disc_r, rt["c1"], rt["c2"], rt["rim_outer"], rt["rim_inner"],
        crest_scale=rt["scale"], num_stripes=7, crest_y_shift=rt["y_shift"],
        rim_glow_color=rt["rim_glow"], full_disc_badge=rt["full_badge"],
    )
    canvas.alpha_composite(left_disc, (left_pos[0] - left_disc.width // 2, left_pos[1] - left_disc.height // 2))
    canvas.alpha_composite(right_disc, (right_pos[0] - right_disc.width // 2, right_pos[1] - right_disc.height // 2))

    # Organic tangent collision VFX scaled cleanly to the feature graphic arena
    draw_organic_collision_vfx(canvas, left_pos, right_pos, scale=0.68)

    # --- RIGHT ZONE TYPOGRAPHY (X: 1210..1956 @2048 -> 605..978 @1024) ---
    right_x = 1948
    title_font_1 = ImageFont.truetype(TEKO_BOLD, 256)
    title_font_2 = ImageFont.truetype(TEKO_BOLD, 272)

    txt_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    tdraw = ImageDraw.Draw(txt_layer)

    # Shadow pass for editorial sports pop
    sh_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sdraw = ImageDraw.Draw(sh_layer)

    b1 = tdraw.textbbox((0, 0), "BOL GOL", font=title_font_1, stroke_width=14)
    w1, h1 = b1[2] - b1[0], b1[3] - b1[1]
    x1 = right_x - w1 - b1[0]
    y1 = 152 - b1[1]

    b2 = tdraw.textbbox((0, 0), "FUTBOL", font=title_font_2, stroke_width=14)
    w2, h2 = b2[2] - b2[0], b2[3] - b2[1]
    x2 = right_x - w2 - b2[0]
    y2 = 152 + h1 + 14 - b2[1]

    sdraw.text((x1, y1 + 14), "BOL GOL", font=title_font_1, fill=(6, 12, 24, 210), stroke_width=16, stroke_fill=(6, 12, 24, 210))
    sdraw.text((x2, y2 + 14), "FUTBOL", font=title_font_2, fill=(6, 12, 24, 210), stroke_width=16, stroke_fill=(6, 12, 24, 210))
    canvas.alpha_composite(sh_layer.filter(ImageFilter.GaussianBlur(radius=14)))

    # Main crisp wordmark: Chalk Cream (#F5F3EA) + Matchday Gold (#F7C35F)
    tdraw.text((x1, y1), "BOL GOL", font=title_font_1, fill=(245, 243, 234, 255), stroke_width=12, stroke_fill=(12, 22, 46, 255))
    tdraw.text((x2, y2), "FUTBOL", font=title_font_2, fill=(247, 195, 95, 255), stroke_width=12, stroke_fill=(12, 22, 46, 255))
    canvas.alpha_composite(txt_layer)

    # Crisp gold accent divider rule right-aligned beneath title
    rule_y = 152 + h1 + 14 + h2 + 34
    rule_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(rule_layer).rounded_rectangle([right_x - 300, rule_y, right_x, rule_y + 8], radius=4, fill=(247, 195, 95, 235))
    canvas.alpha_composite(rule_layer)

    # Localized Tagline (Native Edge DirectWrite/HarfBuzz for complex scripts, Segoe UI Bold for Latin)
    tag_y = rule_y + 24
    if locale in COMPLEX_SCRIPT_LOCALES:
        sz_px = 54 if locale in {"ja-JP", "ko-KR", "th", "hi-IN", "vi"} else 62
        script_block = render_script_text_block(
            [{"text": tagline, "size": sz_px, "color": "#BCE2FF", "weight": 800, "shadow": "0 4px 12px rgba(6,12,24,0.9)"}],
            width=760, height=120, locale=locale, align="right",
        )
        canvas.alpha_composite(script_block, (right_x - 744, tag_y - 16))
    else:
        sub_sz = 56
        sub_font = load_font(SUB_FONT_CANDIDATES, sub_sz)
        sub_draw = ImageDraw.Draw(canvas)
        while sub_sz > 38:
            sub_font = load_font(SUB_FONT_CANDIDATES, sub_sz)
            sb = sub_draw.textbbox((0, 0), tagline, font=sub_font)
            if (sb[2] - sb[0]) <= 720:
                break
            sub_sz -= 2
        sb = sub_draw.textbbox((0, 0), tagline, font=sub_font)
        sw = sb[2] - sb[0]
        sx = right_x - sw - sb[0]
        sy = tag_y - sb[1]
        # Crisp shadow + Baby Blue (#BCE2FF) matching EB Stüdyo & 2027 accent
        t_sub = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d_sub = ImageDraw.Draw(t_sub)
        d_sub.text((sx, sy + 5), tagline, font=sub_font, fill=(6, 12, 24, 210))
        d_sub.text((sx, sy), tagline, font=sub_font, fill=(188, 226, 255, 255))
        canvas.alpha_composite(t_sub)

    # Official transparent EB Stüdyo brand seal bottom-right
    draw_eb_badge(canvas, target_w=430, right_x=right_x, bottom_y=878)

    return canvas.convert("RGB").resize((1024, 500), Image.Resampling.LANCZOS)


def render_itchio_cover_630x500() -> Image.Image:
    """Dedicated 630x500 RGB cover (2x supersampled 1260x1000) for itch.io."""
    W, H = 1260, 1000
    cfg = LOCALE_DERBIES["en-US"]
    cx, cy, R = W * 0.50, H * 0.59, 345.0
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    dist_c = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)

    outer_arr = build_wide_stadium_bg(W, H, cx, cy, R)
    stripe_idx = np.floor((yy - cy) / 86.0).astype(np.int32) % 2
    pitch_arr = np.where(
        stripe_idx[:, :, None] == 0,
        np.array([22.0, 128.0, 68.0], dtype=np.float32),
        np.array([31.0, 156.0, 84.0], dtype=np.float32),
    )
    spot = np.exp(-(((xx - cx) / (R * 1.2)) ** 2 + ((yy - cy) / (R * 1.2)) ** 2) * 1.2)
    pitch_arr = np.clip(pitch_arr * (0.80 + 0.34 * spot[:, :, None]), 0, 255)
    in_alpha = np.clip((R - dist_c) / 2.5 + 0.5, 0.0, 1.0)[:, :, None]
    comp_arr = outer_arr * (1.0 - in_alpha) + pitch_arr * in_alpha
    canvas = Image.fromarray(np.clip(comp_arr, 0, 255).astype(np.uint8), mode="RGB").convert("RGBA")

    marks = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    mdraw = ImageDraw.Draw(marks)
    mdraw.line([(cx - R, cy), (cx + R, cy)], fill=(240, 252, 248, 175), width=10)
    cr = int(R * 0.32)
    mdraw.ellipse([cx - cr, cy - cr, cx + cr, cy + cr], outline=(240, 252, 248, 175), width=10)
    pitch_mask = Image.fromarray(np.clip((R - dist_c) * 127.0 + 127.0, 0, 255).astype(np.uint8))
    marks.putalpha(ImageChops.multiply(marks.split()[3], pitch_mask))
    canvas.alpha_composite(marks)

    draw_real_game_goal_net(canvas, cx, cy, R, angle_center_deg=138.0, half_span_deg=18.5, depth=92.0, frame_width=14, net_width=4)
    arc_pts = [
        (cx + R * math.cos(math.radians(156.5 + 323.0 * (i / 360.0))),
         cy + R * math.sin(math.radians(156.5 + 323.0 * (i / 360.0))))
        for i in range(361)
    ]
    ring_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(ring_layer).line(arc_pts, fill=(248, 252, 255, 255), width=14, joint="curve")
    canvas.alpha_composite(ring_layer)

    disc_r = 136
    left_pos = (int(cx - 110), int(cy + 78))
    right_pos = (int(cx + 100), int(cy - 84))
    lt, rt = cfg["left"], cfg["right"]
    left_disc = make_team_disc(lt["crest"], disc_r, lt["c1"], lt["c2"], lt["rim_outer"], lt["rim_inner"], lt["scale"], 7, lt["y_shift"], lt["rim_glow"], lt["full_badge"])
    right_disc = make_team_disc(rt["crest"], disc_r, rt["c1"], rt["c2"], rt["rim_outer"], rt["rim_inner"], rt["scale"], 7, rt["y_shift"], rt["rim_glow"], rt["full_badge"])
    canvas.alpha_composite(left_disc, (left_pos[0] - left_disc.width // 2, left_pos[1] - left_disc.height // 2))
    canvas.alpha_composite(right_disc, (right_pos[0] - right_disc.width // 2, right_pos[1] - right_disc.height // 2))
    draw_organic_collision_vfx(canvas, left_pos, right_pos, scale=0.60)

    # Top centered title
    font = ImageFont.truetype(TEKO_BOLD, 176)
    tb = ImageDraw.Draw(canvas).textbbox((0, 0), "BOL GOL FUTBOL", font=font, stroke_width=12)
    tx = (W - (tb[2] - tb[0])) // 2 - tb[0]
    ty = 46 - tb[1]
    ImageDraw.Draw(canvas).text((tx, ty), "BOL GOL FUTBOL", font=font, fill=(245, 243, 234, 255), stroke_width=10, stroke_fill=(12, 22, 46, 255))
    draw_eb_badge(canvas, target_w=280, right_x=W - 44, bottom_y=H - 32)
    return canvas.convert("RGB").resize((630, 500), Image.Resampling.LANCZOS)


def main():
    os.makedirs(OUT_LOCALIZED_DIR, exist_ok=True)
    tr_img = None
    for loc in LOCALE_DERBIES:
        img = render_feature_graphic(loc)
        loc_dir = os.path.join(OUT_LOCALIZED_DIR, loc)
        os.makedirs(loc_dir, exist_ok=True)
        out_p = os.path.join(loc_dir, "feature_graphic_1024x500.png")
        img.save(out_p, "PNG", optimize=True)
        assert img.size == (1024, 500) and img.mode == "RGB"
        sz_kb = os.path.getsize(out_p) / 1024.0
        print(f"[{loc:6s}] Feature Graphic -> {out_p} ({sz_kb:.1f} KB, 1024x500 RGB)")
        if loc == "tr-TR":
            tr_img = img

    # Sync default Play Store feature graphic & webfutbol feature graphic
    default_fg = os.path.join(REPO_ROOT, "store_assets", "feature_graphic_1024x500.png")
    tr_img.save(default_fg, "PNG", optimize=True)
    if os.path.exists(os.path.dirname(WEBFUTBOL_FEATURE)):
        tr_img.save(WEBFUTBOL_FEATURE, "PNG", optimize=True)
        print(f"[SYNC] Updated {WEBFUTBOL_FEATURE}")

    # Dedicated itch.io 630x500 cover
    os.makedirs(os.path.dirname(ITCHIO_COVER), exist_ok=True)
    itch_img = render_itchio_cover_630x500()
    itch_img.save(ITCHIO_COVER, "PNG", optimize=True)
    print(f"[SYNC] Updated {ITCHIO_COVER} ({itch_img.size}, {itch_img.mode})")


if __name__ == "__main__":
    main()
