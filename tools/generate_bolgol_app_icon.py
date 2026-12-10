"""
Bol Gol Futbol — Production & Regional App Icon Generator (EB Stüdyo)

Generates crisp, supersampled (2048x2048 -> 1024/512/256/192) derby clash app icons
using authentic in-game copyright-free crests, real pitch.gd goal net geometry,
7-stripe çubuklu team discs, organic tangent collision VFX, and outlined neon baby-blue 2027 text.

Usage:
    python tools/generate_bolgol_app_icon.py --region TR
    python tools/generate_bolgol_app_icon.py --region ES
    python tools/generate_bolgol_app_icon.py --region ALL
    python tools/generate_bolgol_app_icon.py --region TR --no-year
"""
import argparse
import math
import os
import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TEKO_BOLD = os.path.join(REPO_ROOT, "Teko-Bold.ttf")
DEFAULT_OUT_DIR = os.path.join(REPO_ROOT, "store_assets", "brand", "bol_gol_futbol", "regional")

S = 2048  # 2x supersampling for razor-sharp edges

# Pre-configured regional derbies using our own copyright-free in-game crests
REGIONAL_DERBIES = {
    "TR": {
        "label": "Turkiye (FB vs GS)",
        "left_crest": "gs1.png",
        "left_c1": (178, 12, 48),
        "left_c2": (253, 185, 18),
        "left_rim_outer": (255, 224, 130),
        "left_rim_inner": (132, 10, 36),
        "left_rim_glow": (255, 180, 65),
        "left_trail_core": (255, 210, 82),
        "left_trail_glow": (235, 32, 68),
        "right_crest": "fb1.png",
        "right_c1": (12, 34, 92),
        "right_c2": (255, 222, 22),
        "right_rim_outer": (170, 230, 255),
        "right_rim_inner": (10, 24, 68),
        "right_rim_glow": (105, 215, 255),
        "right_trail_core": (255, 238, 95),
        "right_trail_glow": (65, 190, 255),
    },
    "ES": {
        "label": "Spain / LATAM (RMA vs BAR)",
        "left_crest": "bar1.png",
        "left_c1": (165, 0, 68),
        "left_c2": (0, 77, 152),
        "left_rim_outer": (255, 215, 110),
        "left_rim_inner": (110, 0, 48),
        "left_rim_glow": (235, 65, 115),
        "left_trail_core": (255, 200, 90),
        "left_trail_glow": (185, 20, 82),
        "right_crest": "rma1.png",
        "right_c1": (242, 244, 250),
        "right_c2": (212, 175, 55),
        "right_rim_outer": (170, 230, 255),
        "right_rim_inner": (26, 36, 78),
        "right_rim_glow": (120, 215, 255),
        "right_trail_core": (255, 240, 150),
        "right_trail_glow": (95, 195, 255),
    },
    "EN": {
        "label": "UK / Global (LIV vs MCI)",
        "left_crest": "liv1.png",
        "left_c1": (200, 16, 46),
        "left_c2": (150, 10, 34),
        "left_rim_outer": (255, 212, 130),
        "left_rim_inner": (125, 10, 30),
        "left_rim_glow": (245, 65, 85),
        "left_trail_core": (255, 190, 95),
        "left_trail_glow": (220, 25, 55),
        "right_crest": "mc1.png",
        "right_c1": (108, 171, 221),
        "right_c2": (28, 44, 91),
        "right_rim_outer": (175, 234, 255),
        "right_rim_inner": (20, 36, 78),
        "right_rim_glow": (105, 215, 255),
        "right_trail_core": (200, 242, 255),
        "right_trail_glow": (75, 185, 245),
    },
    "IT": {
        "label": "Italy (MIL vs INT)",
        "left_crest": "mil1.png",
        "left_c1": (205, 18, 36),
        "left_c2": (20, 22, 28),
        "left_rim_outer": (255, 210, 125),
        "left_rim_inner": (125, 12, 24),
        "left_rim_glow": (235, 55, 65),
        "left_trail_core": (255, 180, 85),
        "left_trail_glow": (220, 25, 45),
        "right_crest": "int1.png",
        "right_c1": (0, 94, 184),
        "right_c2": (18, 22, 34),
        "right_rim_outer": (170, 230, 255),
        "right_rim_inner": (10, 34, 86),
        "right_rim_glow": (95, 195, 255),
        "right_trail_core": (185, 232, 255),
        "right_trail_glow": (45, 145, 245),
    },
    "DE": {
        "label": "Germany (BAY vs BVB)",
        "left_crest": "bay1.png",
        "left_c1": (220, 5, 45),
        "left_c2": (168, 8, 38),
        "left_rim_outer": (255, 220, 150),
        "left_rim_inner": (135, 8, 32),
        "left_rim_glow": (245, 65, 85),
        "left_trail_core": (255, 195, 100),
        "left_trail_glow": (225, 25, 55),
        "right_crest": "bvb1.png",
        "right_c1": (253, 225, 0),
        "right_c2": (22, 24, 30),
        "right_rim_outer": (255, 240, 140),
        "right_rim_inner": (22, 24, 30),
        "right_rim_glow": (255, 220, 60),
        "right_trail_core": (255, 238, 95),
        "right_trail_glow": (245, 195, 20),
    },
}


def load_crest(filename: str, target_diam: int) -> Image.Image:
    path = os.path.join(REPO_ROOT, filename)
    im = Image.open(path).convert("RGBA")
    bbox = im.getbbox()
    if bbox:
        im = im.crop(bbox)
    scale = target_diam / max(im.width, im.height)
    nw, nh = int(round(im.width * scale)), int(round(im.height * scale))
    return im.resize((nw, nh), Image.Resampling.LANCZOS)


def make_team_disc(
    crest_filename: str,
    radius: int,
    stripe_c1: tuple,
    stripe_c2: tuple,
    rim_outer: tuple,
    rim_inner: tuple,
    crest_scale: float = 0.77,
    num_stripes: int = 7,
    crest_y_shift: float = 0.02,
    rim_glow_color: tuple = None,
) -> Image.Image:
    pad = int(radius * 0.30)
    size = radius * 2 + pad * 2
    cx = cy = size // 2

    disc = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    inner_r = int(radius * 0.885)

    stripes = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sdraw = ImageDraw.Draw(stripes)
    sw = (inner_r * 2.0) / num_stripes
    for i in range(num_stripes):
        x0 = cx - inner_r + i * sw
        x1 = x0 + sw + 1.0
        col = stripe_c1 if i % 2 == 0 else stripe_c2
        sdraw.rectangle([x0, cy - inner_r, x1, cy + inner_r], fill=(*col, 255))

    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    lx = (xx - (cx - inner_r * 0.28)) / inner_r
    ly = (yy - (cy - inner_r * 0.28)) / inner_r
    l_dist = np.sqrt(lx ** 2 + ly ** 2)
    shade = np.clip(1.09 - 0.25 * (l_dist ** 1.45), 0.70, 1.12)
    s_arr = np.array(stripes, dtype=np.float32)
    s_arr[:, :, :3] = np.clip(s_arr[:, :, :3] * shade[:, :, None], 0, 255)
    stripes = Image.fromarray(s_arr.astype(np.uint8), mode="RGBA")

    mask_in = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask_in).ellipse([cx - inner_r, cy - inner_r, cx + inner_r, cy + inner_r], fill=255)

    glow_col = rim_glow_color or rim_outer
    aura = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(aura).ellipse([cx - radius - 10, cy - radius - 10, cx + radius + 10, cy + radius + 10], fill=(*glow_col, 145))
    aura = aura.filter(ImageFilter.GaussianBlur(radius=int(radius * 0.09)))
    disc.alpha_composite(aura)

    rdraw = ImageDraw.Draw(disc)
    rdraw.ellipse([cx - radius, cy - radius, cx + radius, cy + radius], fill=(*rim_outer, 255))
    r2 = int(radius * 0.925)
    rdraw.ellipse([cx - r2, cy - r2, cx + r2, cy + r2], fill=(*rim_inner, 255))

    st_a = ImageChops.multiply(stripes.split()[3], mask_in)
    stripes.putalpha(st_a)
    disc.alpha_composite(stripes)

    crest = load_crest(crest_filename, int(inner_r * 2 * crest_scale))
    crest_x = cx - crest.width // 2
    crest_y = int(cy - crest.height // 2 + inner_r * crest_y_shift)

    c_shadow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    alpha_c = crest.split()[3]
    dark_c = Image.new("RGBA", crest.size, (10, 8, 22, 165))
    c_shadow.paste(dark_c, (crest_x, crest_y + int(radius * 0.038)), alpha_c)
    c_shadow = c_shadow.filter(ImageFilter.GaussianBlur(radius=int(radius * 0.048)))
    disc.alpha_composite(c_shadow)
    disc.alpha_composite(crest, (crest_x, crest_y))

    spec = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(spec).ellipse(
        [cx - int(inner_r * 0.85), cy - int(inner_r * 0.96), cx + int(inner_r * 0.65), cy - int(inner_r * 0.06)],
        fill=(255, 255, 255, 44),
    )
    spec = spec.filter(ImageFilter.GaussianBlur(radius=int(radius * 0.06)))
    sp_a = ImageChops.multiply(spec.split()[3], mask_in)
    spec.putalpha(sp_a)
    disc.alpha_composite(spec)

    ring_hl = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(ring_hl).ellipse(
        [cx - inner_r, cy - inner_r, cx + inner_r, cy + inner_r],
        outline=(255, 255, 255, 95),
        width=max(3, int(radius * 0.02)),
    )
    disc.alpha_composite(ring_hl)
    return disc


def draw_tapered_trail(canvas, p_start, p_end, r_end, color_core, color_glow, curve_offset=(0, 0)):
    glow_layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    core_layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    gdraw = ImageDraw.Draw(glow_layer)
    cdraw = ImageDraw.Draw(core_layer)

    p0 = np.array(p_start, dtype=np.float32)
    p2 = np.array(p_end, dtype=np.float32)
    p1 = (p0 + p2) * 0.5 + np.array(curve_offset, dtype=np.float32)

    steps = 75
    for i in range(steps):
        t = i / (steps - 1)
        pt = (1 - t) ** 2 * p0 + 2 * (1 - t) * t * p1 + t ** 2 * p2
        rad = r_end * (0.05 + 0.95 * (t ** 1.35))
        a_glow = int(170 * (t ** 1.55))
        a_core = int(145 * (t ** 1.95))
        gdraw.ellipse([pt[0] - rad * 1.1, pt[1] - rad * 1.1, pt[0] + rad * 1.1, pt[1] + rad * 1.1], fill=(*color_glow, a_glow))
        cdraw.ellipse([pt[0] - rad * 0.65, pt[1] - rad * 0.65, pt[0] + rad * 0.65, pt[1] + rad * 0.65], fill=(*color_core, a_core))

    canvas.alpha_composite(glow_layer.filter(ImageFilter.GaussianBlur(radius=40)))
    canvas.alpha_composite(core_layer.filter(ImageFilter.GaussianBlur(radius=14)))


def draw_real_game_goal_net(canvas, cx, cy, R, angle_center_deg=45.0, half_span_deg=19.0, depth=195.0):
    ac = math.radians(angle_center_deg)
    a0 = math.radians(angle_center_deg - half_span_deg)
    a1 = math.radians(angle_center_deg + half_span_deg)

    p1 = np.array([cx + R * math.cos(a0), cy + R * math.sin(a0)], dtype=np.float32)
    p2 = np.array([cx + R * math.cos(a1), cy + R * math.sin(a1)], dtype=np.float32)

    out_dir = np.array([math.cos(ac), math.sin(ac)], dtype=np.float32)
    mid_front = (p1 + p2) * 0.5
    b1 = p1 + out_dir * depth + (mid_front - p1) * 0.04
    b2 = p2 + out_dir * depth + (mid_front - p2) * 0.04

    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)

    n_arc = 20
    mouth_pts = [(cx + R * math.cos(a0 + (a1 - a0) * (i / n_arc)), cy + R * math.sin(a0 + (a1 - a0) * (i / n_arc))) for i in range(n_arc + 1)]
    draw.polygon(mouth_pts + [tuple(b2), tuple(b1)], fill=(10, 18, 28, 165))

    net_col = (225, 240, 250, 160)
    for k in range(1, 6):
        t = k / 6.0
        l_pts = [
            tuple(np.array(mouth_pts[i], dtype=np.float32) * (1.0 - t) + (b1 * (1.0 - i / n_arc) + b2 * (i / n_arc)) * t)
            for i in range(n_arc + 1)
        ]
        draw.line(l_pts, fill=net_col, width=5)

    for i in range(1, 12):
        u = i / 12.0
        a = a0 + (a1 - a0) * u
        draw.line([(cx + R * math.cos(a), cy + R * math.sin(a)), tuple(b1 * (1.0 - u) + b2 * u)], fill=net_col, width=5)

    glow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(glow).line([tuple(p1), tuple(b1), tuple(b2), tuple(p2)], fill=(195, 242, 255, 165), width=36, joint="curve")
    canvas.alpha_composite(glow.filter(ImageFilter.GaussianBlur(radius=20)))

    frame_col = (248, 252, 255, 255)
    w_frame = 24
    r_joint = w_frame / 2.0
    draw.line([tuple(p1), tuple(b1)], fill=frame_col, width=w_frame)
    draw.line([tuple(p2), tuple(b2)], fill=frame_col, width=w_frame)
    draw.line([tuple(b1), tuple(b2)], fill=frame_col, width=w_frame)
    for pt in (p1, p2, b1, b2):
        draw.ellipse([pt[0] - r_joint, pt[1] - r_joint, pt[0] + r_joint, pt[1] + r_joint], fill=frame_col)
    canvas.alpha_composite(layer)


def draw_organic_collision_vfx(canvas, p_left, p_right):
    p1 = np.array(p_left, dtype=np.float32)
    p2 = np.array(p_right, dtype=np.float32)
    mid = (p1 + p2) * 0.5
    normal = (p2 - p1) / np.linalg.norm(p2 - p1)
    tangent = np.array([-normal[1], normal[0]], dtype=np.float32)
    tan_angle = math.atan2(tangent[1], tangent[0])

    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
    dx, dy = xx - mid[0], yy - mid[1]
    u = dx * tangent[0] + dy * tangent[1]
    v = dx * normal[0] + dy * normal[1]

    a_outer = np.exp(-(np.sqrt((u / 315.0) ** 2 + (v / 215.0) ** 2) ** 1.65) * 1.45) * 0.85
    a_core = np.exp(-(np.sqrt((u / 155.0) ** 2 + (v / 72.0) ** 2) ** 1.55) * 1.85) * 0.99
    a_flare = np.exp(-(np.sqrt((u / 435.0) ** 2 + (v / 32.0) ** 2) ** 1.45) * 2.05) * 0.88

    vfx_arr = np.zeros((S, S, 4), dtype=np.float32)
    vfx_arr[:, :, 0] = np.clip(a_outer * 255.0 + a_flare * 215.0 + a_core * 255.0, 0, 255)
    vfx_arr[:, :, 1] = np.clip(a_outer * 198.0 + a_flare * 242.0 + a_core * 252.0, 0, 255)
    vfx_arr[:, :, 2] = np.clip(a_outer * 90.0 + a_flare * 255.0 + a_core * 242.0, 0, 255)
    vfx_arr[:, :, 3] = np.clip((a_outer * 0.85 + a_flare * 0.68 + a_core * 0.98) * 255.0, 0, 255)
    canvas.alpha_composite(Image.fromarray(vfx_arr.astype(np.uint8), mode="RGBA"))

    wave = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    wdraw = ImageDraw.Draw(wave)
    wdraw.ellipse([mid[0] - 255, mid[1] - 255, mid[0] + 255, mid[1] + 255], outline=(255, 245, 200, 105), width=10)
    wdraw.ellipse([mid[0] - 165, mid[1] - 165, mid[0] + 165, mid[1] + 165], outline=(220, 248, 255, 135), width=7)
    canvas.alpha_composite(wave.filter(ImageFilter.GaussianBlur(radius=8)))

    rng = np.random.default_rng(2027)
    sparks_glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    sparks_core = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    sg, sc = ImageDraw.Draw(sparks_glow), ImageDraw.Draw(sparks_core)
    spark_colors = [(255, 228, 110), (255, 252, 242), (145, 232, 255), (255, 115, 95)]

    for side in (-1.0, 1.0):
        base_ang = tan_angle if side > 0 else (tan_angle + math.pi)
        for j in range(18):
            ang = base_ang + rng.uniform(-0.52, 0.52)
            dist = rng.uniform(95, 455)
            falloff = float(np.clip(1.0 - (dist - 95) / 410.0, 0.30, 1.0))
            sx, sy = mid[0] + dist * math.cos(ang), mid[1] + dist * math.sin(ang)
            col = spark_colors[j % len(spark_colors)]
            if j % 3 != 0:
                slen = rng.uniform(34, 96) * falloff
                w_core = max(4, int(round(13 * falloff)))
                p_a = (sx - slen * 0.45 * math.cos(ang), sy - slen * 0.45 * math.sin(ang))
                p_b = (sx + slen * 0.55 * math.cos(ang), sy + slen * 0.55 * math.sin(ang))
                sg.line([p_a, p_b], fill=(*col, int(220 * falloff)), width=w_core * 3)
                sc.line([p_a, p_b], fill=(255, 253, 244, int(248 * falloff)), width=w_core)
            else:
                sr = rng.uniform(9, 21) * falloff
                sg.ellipse([sx - sr * 2.4, sy - sr * 2.4, sx + sr * 2.4, sy + sr * 2.4], fill=(*col, int(210 * falloff)))
                sc.ellipse([sx - sr, sy - sr, sx + sr, sy + sr], fill=(255, 254, 246, int(250 * falloff)))

    canvas.alpha_composite(sparks_glow.filter(ImageFilter.GaussianBlur(radius=16)))
    canvas.alpha_composite(sparks_core.filter(ImageFilter.GaussianBlur(radius=2)))


def draw_outlined_year(canvas, year_text: str = "2027"):
    strip_w, strip_h = 1200, 420
    strip = Image.new("RGBA", (strip_w, strip_h), (0, 0, 0, 0))
    font = ImageFont.truetype(TEKO_BOLD, 255) if os.path.exists(TEKO_BOLD) else ImageFont.load_default()
    tb = ImageDraw.Draw(strip).textbbox((0, 0), year_text, font=font, stroke_width=24)
    tx = (strip_w - (tb[2] - tb[0])) // 2 - tb[0]
    ty = (strip_h - (tb[3] - tb[1])) // 2 - tb[1]

    tglow = Image.new("RGBA", (strip_w, strip_h), (0, 0, 0, 0))
    ImageDraw.Draw(tglow).text((tx, ty), year_text, font=font, fill=(90, 222, 255, 230), stroke_width=30, stroke_fill=(80, 212, 255, 210))
    strip.alpha_composite(tglow.filter(ImageFilter.GaussianBlur(radius=24)))

    tshad = Image.new("RGBA", (strip_w, strip_h), (0, 0, 0, 0))
    ImageDraw.Draw(tshad).text((tx, ty + 14), year_text, font=font, fill=(8, 12, 26, 200), stroke_width=26, stroke_fill=(8, 12, 26, 200))
    strip.alpha_composite(tshad.filter(ImageFilter.GaussianBlur(radius=12)))

    ImageDraw.Draw(strip).text((tx, ty), year_text, font=font, fill=(206, 244, 255, 255), stroke_width=22, stroke_fill=(14, 22, 46, 255))
    rot = strip.rotate(45, resample=Image.Resampling.BICUBIC, expand=True)
    canvas.alpha_composite(rot, (-295, -295))


def build_stadium_bg(w, h, cx, cy, R):
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    dist_c = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)
    t = np.clip((dist_c - R) / (w * 0.45), 0.0, 1.0)
    bg = np.array([16.0, 56.0, 62.0], dtype=np.float32) * (1.0 - t[:, :, None]) + np.array([15.0, 24.0, 52.0], dtype=np.float32) * t[:, :, None]
    rim_halo = np.exp(-((dist_c - R) / 140.0) ** 2)
    bg[:, :, 0] += rim_halo * 22.0
    bg[:, :, 1] += rim_halo * 68.0
    bg[:, :, 2] += rim_halo * 76.0
    rings = np.sin((dist_c - R) * 0.055) * 0.5 + 0.5
    bg += rings[:, :, None] * 5.0 * (1.0 - t[:, :, None] * 0.5)
    beam = np.exp(-(((xx - w * 0.85) * 0.65 + (yy - h * 0.15) * 0.75) / 360.0) ** 2) * 0.35
    bg[:, :, 0] += beam * 40.0
    bg[:, :, 1] += beam * 95.0
    bg[:, :, 2] += beam * 125.0
    return np.clip(bg, 0, 255)


def generate_region_icon(region_code: str, out_dir: str, year_text: str = "2027"):
    cfg = REGIONAL_DERBIES[region_code]
    cx, cy, R = S * 0.35, S * 0.35, S * 0.575
    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
    dist_c = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)

    outer_arr = build_stadium_bg(S, S, cx, cy, R)
    stripe_idx = np.floor((yy - cy) / 152.0).astype(np.int32) % 2
    pitch_arr = np.where(stripe_idx[:, :, None] == 0, np.array([22.0, 128.0, 68.0], dtype=np.float32), np.array([31.0, 156.0, 84.0], dtype=np.float32))
    spot = np.exp(-(((xx - S * 0.46) / (S * 0.62)) ** 2 + ((yy - S * 0.45) / (S * 0.62)) ** 2) * 1.40)
    pitch_arr = np.clip(pitch_arr * (0.78 + 0.38 * spot[:, :, None]), 0, 255)

    in_alpha = np.clip((R - dist_c) / 3.0 + 0.5, 0.0, 1.0)[:, :, None]
    comp_arr = outer_arr * (1.0 - in_alpha) + pitch_arr * in_alpha
    comp_arr += np.random.default_rng(402).normal(0.0, 2.0, size=(S, S, 1)).astype(np.float32)
    canvas = Image.fromarray(np.clip(comp_arr, 0, 255).astype(np.uint8), mode="RGB").convert("RGBA")

    marks = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    mdraw = ImageDraw.Draw(marks)
    mdraw.line([(cx - R, cy), (cx + R, cy)], fill=(240, 252, 248, 175), width=16)
    cr = int(S * 0.19)
    mdraw.ellipse([cx - cr, cy - cr, cx + cr, cy + cr], outline=(240, 252, 248, 175), width=16)
    mdraw.ellipse([cx - 22, cy - 22, cx + 22, cy + 22], fill=(245, 255, 250, 215))
    pitch_mask = Image.fromarray(np.clip((R - dist_c) * 127.0 + 127.0, 0, 255).astype(np.uint8))
    marks.putalpha(ImageChops.multiply(marks.split()[3], pitch_mask))
    canvas.alpha_composite(marks)

    draw_real_game_goal_net(canvas, cx, cy, R, angle_center_deg=45.0, half_span_deg=19.0, depth=195.0)

    arc_pts = [
        (cx + R * math.cos(math.radians(64.0 + 322.0 * (i / 360.0))), cy + R * math.sin(math.radians(64.0 + 322.0 * (i / 360.0))))
        for i in range(361)
    ]
    ring_glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(ring_glow).line(arc_pts, fill=(165, 238, 255, 170), width=48, joint="curve")
    canvas.alpha_composite(ring_glow.filter(ImageFilter.GaussianBlur(radius=22)))
    ring_layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(ring_layer).line(arc_pts, fill=(248, 252, 255, 255), width=24, joint="curve")
    canvas.alpha_composite(ring_layer)

    disc_r = int(S * 0.205)
    left_pos = (int(S * 0.315), int(S * 0.595))
    right_pos = (int(S * 0.615), int(S * 0.312))

    draw_tapered_trail(canvas, (S * 0.02, S * 0.91), left_pos, disc_r * 0.90, cfg["left_trail_core"], cfg["left_trail_glow"], (45, 105))
    draw_tapered_trail(canvas, (S * 0.91, S * 0.02), right_pos, disc_r * 0.90, cfg["right_trail_core"], cfg["right_trail_glow"], (105, 45))

    for px, py in (left_pos, right_pos):
        sh = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        ImageDraw.Draw(sh).ellipse([px - disc_r * 0.98, py - disc_r * 0.92 + 34, px + disc_r * 0.98, py + disc_r * 1.02 + 34], fill=(6, 14, 18, 170))
        canvas.alpha_composite(sh.filter(ImageFilter.GaussianBlur(radius=32)))

    left_disc = make_team_disc(cfg["left_crest"], disc_r, cfg["left_c1"], cfg["left_c2"], cfg["left_rim_outer"], cfg["left_rim_inner"], 0.76, 7, 0.01, cfg["left_rim_glow"])
    right_disc = make_team_disc(cfg["right_crest"], disc_r, cfg["right_c1"], cfg["right_c2"], cfg["right_rim_outer"], cfg["right_rim_inner"], 0.78, 7, 0.03, cfg["right_rim_glow"])
    canvas.alpha_composite(left_disc, (left_pos[0] - left_disc.width // 2, left_pos[1] - left_disc.height // 2))
    canvas.alpha_composite(right_disc, (right_pos[0] - right_disc.width // 2, right_pos[1] - right_disc.height // 2))

    draw_organic_collision_vfx(canvas, left_pos, right_pos)
    if year_text:
        draw_outlined_year(canvas, year_text)

    os.makedirs(out_dir, exist_ok=True)
    im1024 = canvas.convert("RGB").resize((1024, 1024), Image.Resampling.LANCZOS)
    im512 = im1024.resize((512, 512), Image.Resampling.LANCZOS)
    suffix = f"_{year_text}" if year_text else "_clean"
    p1024 = os.path.join(out_dir, f"bol_gol_{region_code.lower()}{suffix}_1024.png")
    p512 = os.path.join(out_dir, f"bol_gol_{region_code.lower()}{suffix}_512.png")
    im1024.save(p1024, "PNG")
    im512.save(p512, "PNG")
    print(f"[{region_code}] {cfg['label']} -> {p512}")


def main():
    parser = argparse.ArgumentParser(description="Generate localized Bol Gol Futbol derby app icons.")
    parser.add_argument("--region", default="TR", choices=list(REGIONAL_DERBIES.keys()) + ["ALL"])
    parser.add_argument("--year", default="2027", help="Diagonal corner year badge (pass empty string to omit)")
    parser.add_argument("--no-year", action="store_true", help="Omit diagonal year text")
    parser.add_argument("--out", default=DEFAULT_OUT_DIR)
    args = parser.parse_args()

    yr = "" if args.no_year else args.year
    targets = list(REGIONAL_DERBIES.keys()) if args.region == "ALL" else [args.region]
    for code in targets:
        generate_region_icon(code, args.out, yr)


if __name__ == "__main__":
    main()
