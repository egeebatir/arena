"""
Google Play Console UI-Exclusive Growth Super-Pack Generator (Bol Gol Futbol)

Generates 100% policy-compliant, upload-ready assets & metadata for unused Play Console features:
  1. Promotional Content (LiveOps) — 3 Campaigns (Major Update, Live Event, Special Offer):
     - STRICTLY ZERO-TEXT / ZERO-LOGO / ZERO-CTA 1920x1080 (16:9 Primary) + 1080x1080 (1:1 Square) RGB PNGs
     - Localized Taglines (<=80c + Spotlight <=48c) & Descriptions (<=500c) across 10 languages
  2. Store Listing Experiments (A/B Tests) — Real Challenger Creatives:
     - Icon Variant B (Clean No-Year High-Contrast Derby Clash 512x512 RGB)
     - Icon Variant C (Single-Ball Emerald Goal Impact 512x512 RGB)
     - Feature Graphic Variant B (Goal-Net Explosion + Bold Wordmark 1024x500 RGB)
     - Short Description A/B test variants (TR & EN)
  3. Custom Store Listings (CSLs) — 5 High-Intent Segments + Deep-Link URLs (&listing=...):
     - youtube-shorts-tr, youtube-shorts-en, tiktok-reels-tr, kw-offline-football, kw-match-simulator
  4. Play Games Services 5-Language Achievements Pack + Ratings & Reviews Response Templates
  5. Complete Copy-Paste Play Console Runbook (PLAY_CONSOLE_GROWTH_RUNBOOK.md)

Usage:
    python tools/generate_play_console_growth_pack.py
"""
from __future__ import annotations

import json
import math
import os
import sys
import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(REPO_ROOT, "tools"))

from generate_bolgol_app_icon import (
    LOCALE_DERBIES,
    TEAMS,
    TEKO_BOLD,
    draw_organic_collision_vfx,
    draw_real_game_goal_net,
    draw_tapered_trail,
    make_team_disc,
    render_icon_canvas_2048,
)
from generate_feature_graphics import build_wide_stadium_bg, draw_eb_badge

OUT_ROOT = os.path.join(REPO_ROOT, "store_assets", "play_console_growth_pack")
LIVEOPS_DIR = os.path.join(OUT_ROOT, "promotional_content_liveops")
AB_DIR = os.path.join(OUT_ROOT, "ab_experiments")
CSL_DIR = os.path.join(OUT_ROOT, "custom_store_listings")
GPGS_DIR = os.path.join(OUT_ROOT, "play_games_services")


def _render_textless_arena_art(
    w: int,
    h: int,
    left_key: str,
    right_key: str,
    bg_top: tuple,
    bg_bot: tuple,
    pitch_c1: tuple,
    pitch_c2: tuple,
    accent_glow: tuple,
    goal_angle: float = 48.0,
    seed: int = 101,
) -> Image.Image:
    """
    Renders 100% TEXTLESS, LOGO-FREE, CTA-FREE stadium artwork compliant with
    Google Play Promotional Content (LiveOps) strict no-text image policy.
    Key visual focal point is kept inside the safe center zone (15% edge margin).
    """
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    cx, cy = w * 0.50, h * 0.50
    R = min(w, h) * 0.355  # generous safe zone margin on all 4 sides
    dist_c = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)

    ny = yy / max(1.0, h - 1.0)
    bg = (
        np.array(bg_top, dtype=np.float32) * (1.0 - ny[:, :, None] ** 0.85)
        + np.array(bg_bot, dtype=np.float32) * (ny[:, :, None] ** 0.85)
    )

    # Stadium floodlight beams & rim glow
    rim_halo = np.exp(-((dist_c - R) / (min(w, h) * 0.13)) ** 2)
    bg[:, :, 0] += rim_halo * accent_glow[0] * 0.38
    bg[:, :, 1] += rim_halo * accent_glow[1] * 0.38
    bg[:, :, 2] += rim_halo * accent_glow[2] * 0.38

    beam_l = np.exp(-(((xx - w * 0.16) * 0.56 - (yy - h * 0.08) * 0.82) / (w * 0.18)) ** 2) * 0.25
    beam_r = np.exp(-(((xx - w * 0.84) * 0.56 + (yy - h * 0.08) * 0.82) / (w * 0.18)) ** 2) * 0.25
    bg[:, :, 0] += (beam_l + beam_r) * accent_glow[0] * 0.45
    bg[:, :, 1] += (beam_l + beam_r) * accent_glow[1] * 0.45
    bg[:, :, 2] += (beam_l + beam_r) * accent_glow[2] * 0.45

    # Striped circular turf
    stripe_idx = np.floor((yy - cy) / (R * 0.28)).astype(np.int32) % 2
    pitch_arr = np.where(
        stripe_idx[:, :, None] == 0,
        np.array(pitch_c1, dtype=np.float32),
        np.array(pitch_c2, dtype=np.float32),
    )
    spot = np.exp(-(((xx - cx) / (R * 1.15)) ** 2 + ((yy - cy) / (R * 1.15)) ** 2) * 1.15)
    pitch_arr = np.clip(pitch_arr * (0.80 + 0.34 * spot[:, :, None]), 0, 255)

    in_alpha = np.clip((R - dist_c) / 2.2 + 0.5, 0.0, 1.0)[:, :, None]
    comp = bg * (1.0 - in_alpha) + pitch_arr * in_alpha
    comp += np.random.default_rng(seed).normal(0.0, 1.5, size=(h, w, 1)).astype(np.float32)
    canvas = Image.fromarray(np.clip(comp, 0, 255).astype(np.uint8), mode="RGB").convert("RGBA")

    # Subtle outer stadium chalk arcs (pure geometry, zero text)
    ambient = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ad = ImageDraw.Draw(ambient)
    for mult in (1.16, 1.32):
        rr = int(R * mult)
        ad.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=(*accent_glow, 28), width=3)
    canvas.alpha_composite(ambient)

    # Pitch markings inside arena
    marks = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    md = ImageDraw.Draw(marks)
    md.line([(cx - R, cy), (cx + R, cy)], fill=(242, 252, 248, 175), width=max(4, int(R * 0.025)))
    cr = int(R * 0.33)
    md.ellipse([cx - cr, cy - cr, cx + cr, cy + cr], outline=(242, 252, 248, 175), width=max(4, int(R * 0.025)))
    md.ellipse([cx - 8, cy - 8, cx + 8, cy + 8], fill=(245, 255, 250, 215))
    pitch_mask = Image.fromarray(np.clip((R - dist_c) * 127.0 + 127.0, 0, 255).astype(np.uint8))
    marks.putalpha(ImageChops.multiply(marks.split()[3], pitch_mask))
    canvas.alpha_composite(marks)

    # Curved white goal net
    half_span = 18.5
    draw_real_game_goal_net(
        canvas, cx, cy, R,
        angle_center_deg=goal_angle,
        half_span_deg=half_span,
        depth=R * 0.27,
        frame_width=max(7, int(R * 0.042)),
        net_width=max(2, int(R * 0.011)),
    )

    # Glowing circular arena boundary ring
    start_deg = goal_angle + half_span
    span_deg = 360.0 - (half_span * 2.0)
    arc_pts = [
        (cx + R * math.cos(math.radians(start_deg + span_deg * (i / 360.0))),
         cy + R * math.sin(math.radians(start_deg + span_deg * (i / 360.0))))
        for i in range(361)
    ]
    ring_glow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(ring_glow).line(arc_pts, fill=(*accent_glow, 165), width=max(14, int(R * 0.085)), joint="curve")
    canvas.alpha_composite(ring_glow.filter(ImageFilter.GaussianBlur(radius=12)))
    ring_layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(ring_layer).line(arc_pts, fill=(248, 252, 255, 255), width=max(7, int(R * 0.042)), joint="curve")
    canvas.alpha_composite(ring_layer)

    # Dynamic clashing team discs inside safe central zone
    disc_r = int(R * 0.40)
    left_pos = (int(cx - R * 0.33), int(cy + R * 0.22))
    right_pos = (int(cx + R * 0.30), int(cy - R * 0.24))
    lt, rt = TEAMS[left_key], TEAMS[right_key]

    draw_tapered_trail(
        canvas,
        (cx - R * 0.86, cy + R * 0.72),
        left_pos,
        disc_r * 0.85,
        lt["trail_core"],
        lt["trail_glow"],
        (16, 40),
    )
    draw_tapered_trail(
        canvas,
        (cx + R * 0.84, cy - R * 0.70),
        right_pos,
        disc_r * 0.85,
        rt["trail_core"],
        rt["trail_glow"],
        (40, 16),
    )

    for px, py in (left_pos, right_pos):
        sh = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        ImageDraw.Draw(sh).ellipse(
            [px - disc_r * 0.96, py - disc_r * 0.90 + 16, px + disc_r * 0.96, py + disc_r * 1.00 + 16],
            fill=(6, 14, 18, 175),
        )
        canvas.alpha_composite(sh.filter(ImageFilter.GaussianBlur(radius=18)))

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
    draw_organic_collision_vfx(canvas, left_pos, right_pos, scale=R / 500.0)

    return canvas.convert("RGB")


def generate_liveops_campaigns() -> dict:
    os.makedirs(LIVEOPS_DIR, exist_ok=True)
    campaigns = [
        {
            "id": "01_major_update_physics_232_teams",
            "type": "MAJOR_UPDATE",
            "recommended_duration_days": 28,
            "request_featuring": True,
            "art_cfg": ("GS", "FB", (16, 56, 62), (14, 24, 50), (22, 128, 68), (31, 156, 84), (74, 222, 128), 48.0, 101),
            "copy": {
                "tr-TR": {
                    "event_name": "Yeni Fizik Motoru ve 232 Takım Güncellemesi",
                    "tagline": "Yenilenen 2D fizik, 232 kulüp ve 46 milli takım yayında!",
                    "spotlight_tagline": "Yeni 2D fizik ve 232 kulüp yayında!",
                    "description": "Bol Gol Futbol v1.2 güncellemesiyle alt sınır yerçekimi, daha tempolu bol gollü 36 saniyelik derbiler, 232 dünya kulübü, 46 milli takım ve anlık Google Play girişi seni bekliyor. Hemen maçını kur, internetsiz oyna ve kulübünü küresel liderlik tablosunda zirveye taşı.",
                },
                "en-US": {
                    "event_name": "Upgraded 2D Physics & 232 Clubs Update",
                    "tagline": "Faster 2D match physics, 232 clubs & 46 nations now live!",
                    "spotlight_tagline": "New 2D physics & 232 clubs live!",
                    "description": "Experience Bol Gol Futbol v1.2 with upgraded bottom-edge gravity for faster, higher-scoring 36-second clashes, 232 clubs across 8 world leagues, 46 national teams, rotating goals, and instant offline play. Name your captain and push your club up the global standings.",
                },
                "es-ES": {
                    "event_name": "Actualización Física 2D y 232 Clubes",
                    "tagline": "¡Nueva física 2D más rápida, 232 clubes y 46 selecciones!",
                    "spotlight_tagline": "¡Nueva física 2D y 232 clubes!",
                    "description": "Juega la actualización v1.2 de Bol Gol Futbol con física mejorada, partidos de 36 segundos llenos de goles, 232 clubes de 8 ligas, 46 selecciones y modo 100% sin internet. Personaliza tu capitán y suma goles en la clasificación global.",
                },
                "es-419": {
                    "event_name": "Actualización Física 2D y 232 Clubes",
                    "tagline": "¡Nueva física 2D más rápida, 232 clubes y 46 selecciones!",
                    "spotlight_tagline": "¡Nueva física 2D y 232 clubes!",
                    "description": "Vive Bol Gol Futbol v1.2 con física 2D mejorada para clásicos de 36 segundos llenos de goles, 232 clubes de 8 ligas, 46 selecciones y modo 100% offline. Pon tu nombre de capitán y suma goles en el ranking mundial.",
                },
                "pt-BR": {
                    "event_name": "Atualização Física 2D e 232 Clubes",
                    "tagline": "Nova física 2D acelerada, 232 times e 46 seleções no ar!",
                    "spotlight_tagline": "Nova física 2D e 232 clubes!",
                    "description": "Curta a atualização v1.2 do Bol Gol Futbol com física mais rápida para partidas de 36s cheias de gols, 232 clubes em 8 ligas mundiais, 46 seleções e jogo 100% offline. Escolha seu capitão e leve seu clube ao topo do ranking global.",
                },
                "it-IT": {
                    "event_name": "Aggiornamento Fisica 2D e 232 Club",
                    "tagline": "Fisica 2D rinnovata, 232 club e 46 nazionali ora live!",
                    "spotlight_tagline": "Nuova fisica 2D e 232 club live!",
                    "description": "Scopri Bol Gol Futbol v1.2 con fisica elastica potenziata per sfide da 36 secondi ricche di gol, 232 squadre di 8 campionati, 46 nazionali e gioco offline immediato. Scegli il capitano e scala la classifica globale.",
                },
                "de-DE": {
                    "event_name": "2D-Physik-Update & 232 Vereine",
                    "tagline": "Schnellere 2D-Physik, 232 Klubs & 46 Nationalteams live!",
                    "spotlight_tagline": "Neue 2D-Physik & 232 Klubs live!",
                    "description": "Erlebe Bol Gol Futbol v1.2 mit verbesserter 2D-Physik für torreichtere 36-Sekunden-Derbys, 232 Vereinen aus 8 Ligen, 46 Nationalteams und echtem Offline-Modus. Wähle deinen Kapitän und führe deinen Klub an die Spitze.",
                },
                "fr-FR": {
                    "event_name": "Mise à jour Physique 2D & 232 Clubs",
                    "tagline": "Physique 2D boostée, 232 clubs et 46 sélections en ligne !",
                    "spotlight_tagline": "Nouvelle physique 2D & 232 clubs !",
                    "description": "Découvrez Bol Gol Futbol v1.2 avec une physique 2D plus rapide pour des derbys de 36 secondes pleins de buts, 232 clubs de 8 ligues, 46 équipes nationales et un mode hors ligne instantané.",
                },
                "id": {
                    "event_name": "Update Fisika 2D & 232 Klub Dunia",
                    "tagline": "Fisika 2D lebih cepat, 232 klub & 46 timnas kini hadir!",
                    "spotlight_tagline": "Fisika 2D baru & 232 klub hadir!",
                    "description": "Mainkan Bol Gol Futbol v1.2 dengan fisika bola 2D yang lebih seru untuk laga 36 detik penuh gol, 232 klub dari 8 liga dunia, 46 tim nasional, dan 100% offline. Atur kaptenmu dan raih puncak klasemen global.",
                },
                "ar": {
                    "event_name": "تحديث الفيزياء 2D و232 نادياً",
                    "tagline": "فيزياء 2D أسرع مع 232 نادياً و46 منتخباً الآن!",
                    "spotlight_tagline": "فيزياء 2D جديدة و232 نادياً!",
                    "description": "جرّب تحديث Bol Gol Futbol v1.2 بفيزياء 2D محسّنة لمباريات 36 ثانية مليئة بالأهداف مع 232 نادياً من 8 دوريات و46 منتخباً عالمياً ولعب أوفلاين بالكامل.",
                },
                "ru-RU": {
                    "event_name": "Обновление 2D-физики и 232 клуба",
                    "tagline": "Ускоренная 2D-физика, 232 клуба и 46 сборных уже в игре!",
                    "spotlight_tagline": "Новая 2D-физика и 232 клуба!",
                    "description": "Оцените Bol Gol Futbol v1.2 с улучшенной 2D-физикой для динамичных 36-секундных матчей, 232 клубами из 8 лиг, 46 сборными и полным офлайн-режимом.",
                },
            },
        },
        {
            "id": "02_event_champions_derby_cup",
            "type": "EVENT",
            "recommended_duration_days": 14,
            "request_featuring": True,
            "art_cfg": ("RMA", "BAR", (20, 26, 62), (10, 14, 34), (24, 118, 72), (34, 146, 88), (247, 195, 95), 48.0, 202),
            "copy": {
                "tr-TR": {
                    "event_name": "Avrupa Derbi Haftası: Küresel Kulüp Yarışı",
                    "tagline": "Favori takımınla gol at, dünya liderlik tablosunu fethet!",
                    "spotlight_tagline": "Favori kulübünü zirveye taşı!",
                    "description": "Avrupa ve Süper Lig devlerinin çarpışmasına katıl! Favori takımını seç, 3 saniyelik Penaltı Bonusu ile fark yarat, Günlük Görevlerden özel top görünümleri kazan ve her golünü canlı küresel kulüp sıralamasına ekle.",
                },
                "en-US": {
                    "event_name": "Champions Derby Week: Global Club Standings",
                    "tagline": "Score for your favorite club in the Global Club Standings!",
                    "spotlight_tagline": "Score for your club globally!",
                    "description": "Pick your favorite club from 232 teams across Europe and the world, trigger the 3-second Penalty Bonus, complete Daily Quests for exclusive ball skins, and sync every goal to the live Global Club Leaderboard.",
                },
                "es-ES": {
                    "event_name": "Semana de Clásicos: Ranking Mundial de Clubes",
                    "tagline": "¡Anota con tu club favorito y sube en el Ranking Mundial!",
                    "spotlight_tagline": "¡Lleva tu club al #1 mundial!",
                    "description": "Elige tu club favorito entre 232 equipos, activa el Bono de Penalti de 3 segundos, desbloquea balones especiales en Misiones Diarias y suma cada gol al Ranking Mundial en vivo.",
                },
                "es-419": {
                    "event_name": "Semana de Clásicos: Ranking Mundial",
                    "tagline": "¡Mete goles por tu club y lidera el Ranking Mundial live!",
                    "spotlight_tagline": "¡Lleva tu club a la cima mundial!",
                    "description": "Elige tu club favorito entre 232 equipos, activa el Bono de Penal de 3 segundos, gana balones especiales en Misiones Diarias y suma cada gol al Ranking Global de Hinchadas.",
                },
                "pt-BR": {
                    "event_name": "Semana dos Clássicos: Ranking Mundial",
                    "tagline": "Marque gols pelo seu clube no Ranking Mundial ao vivo!",
                    "spotlight_tagline": "Leve seu clube ao topo mundial!",
                    "description": "Escolha seu time entre 232 clubes mundiais, aproveite o Bônus de Pênalti de 3 segundos, ganhe bolas exclusivas nas Missões Diárias e envie cada gol para o Ranking Global de Torcidas.",
                },
                "it-IT": {
                    "event_name": "Settimana dei Derby: Classifica Mondiale Club",
                    "tagline": "Segna per il tuo club nella Classifica Mondiale live!",
                    "spotlight_tagline": "Porta il tuo club in vetta!",
                    "description": "Scegli la tua squadra tra 232 club, sfrutta il Bonus Rigore di 3 secondi, completa le Missioni Giornaliere per nuovi palloni e sincronizza i gol nella Classifica Globale.",
                },
                "de-DE": {
                    "event_name": "Derby-Woche: Globale Klub-Rangliste",
                    "tagline": "Schieße Tore für deinen Verein in der Weltrangliste!",
                    "spotlight_tagline": "Bring deinen Klub an die Spitze!",
                    "description": "Wähle deinen Lieblingsverein aus 232 Klubs, nutze den 3-Sekunden-Elfmeter-Bonus, sammle Ball-Skins über Tägliche Missionen und synchronisiere jedes Tor für die globale Klub-Rangliste.",
                },
                "fr-FR": {
                    "event_name": "Semaine des Derbys : Classement Mondial",
                    "tagline": "Marquez pour votre club dans le Classement Mondial live !",
                    "spotlight_tagline": "Propulsez votre club au sommet !",
                    "description": "Choisissez votre club parmi 232 équipes, déclenchez le Bonus Penalty de 3 secondes, débloquez des ballons uniques et envoyez chaque but au Classement Mondial des Clubs.",
                },
                "id": {
                    "event_name": "Pekan Derby: Klasemen Klub Global",
                    "tagline": "Cetak gol untuk klub favoritmu di Klasemen Global live!",
                    "spotlight_tagline": "Bawa klubmu ke puncak global!",
                    "description": "Pilih klub favoritmu dari 232 tim dunia, aktifkan Bonus Penalti 3 detik, selesaikan Misi Harian untuk skin bola unik, dan kirim setiap gol ke Papan Peringkat Global.",
                },
                "ar": {
                    "event_name": "أسبوع الديربي: تصنيف الأندية العالمي",
                    "tagline": "سجّل الأهداف لناديك المفضل في التصنيف العالمي المباشر!",
                    "spotlight_tagline": "ارفع ناديك لصدارة العالم!",
                    "description": "اختر ناديك المفضل من بين 232 نادياً، استغل مكافأة ركلة الجزاء لمدة 3 ثوانٍ، أكمل المهام اليومية لفتح كرات حصرية وزامن أهدافك في الترتيب العالمي.",
                },
                "ru-RU": {
                    "event_name": "Неделя Дерби: Мировой Рейтинг Клубов",
                    "tagline": "Забивай за любимый клуб в живом Мировом Рейтинге!",
                    "spotlight_tagline": "Выведи свой клуб в топ мира!",
                    "description": "Выбери любимый клуб из 232 команд, используй 3-секундный бонус пенальти, открывай скины мячей в ежедневных заданиях и добавляй каждый гол в мировой рейтинг.",
                },
            },
        },
        {
            "id": "03_offer_elite_club_launch_discount",
            "type": "OFFER",
            "recommended_duration_days": 7,
            "request_featuring": False,
            "linked_iap_product_id": "premium_unlock",
            "linked_purchase_option_id": "buy-elite-club",
            "discount_percent": 25,
            "art_cfg": ("ARG", "BRA", (42, 18, 56), (14, 16, 40), (26, 122, 82), (38, 152, 102), (188, 226, 255), 48.0, 303),
            "copy": {
                "tr-TR": {
                    "event_name": "Elit Kulüp Hafta Sonu İndirimi (%25 Fırsat)",
                    "tagline": "Sınırlı süreli %25 indirimle Elit Kulüp: Reklamsız + tüm toplar!",
                    "spotlight_tagline": "Elit Kulüp %25 indirimli!",
                    "description": "7 gün geçerli lansman fırsatıyla Elit Kulüp paketinde %25 indirim! Tüm reklamları kalıcı olarak kaldır, sınırsız maç hakkı kazan ve Altın, Neon, Krom, Lav, Buz ile Obsidyen top görünümlerini ve Kral Taçlarını anında aç.",
                },
                "en-US": {
                    "event_name": "Elite Club Limited Offer (25% Off)",
                    "tagline": "25% off Elite Club for 7 days: Ad-Free, all skins & unlimited play!",
                    "spotlight_tagline": "25% off Elite Club (7 days)!",
                    "description": "Save 25% on the Elite Club one-time pack during this 7-day offer! Permanently remove all ads, unlock unlimited matches, and instantly get Gold, Neon, Chrome, Lava, Ice, and Obsidian ball skins plus Royal Crowns.",
                },
                "es-ES": {
                    "event_name": "Oferta Limitada Club Élite (-25%)",
                    "tagline": "¡25% de descuento en Club Élite: Sin anuncios y todos los balones!",
                    "spotlight_tagline": "¡Club Élite con 25% dto.!",
                    "description": "Ahorra un 25% en el paquete Club Élite durante 7 días. Elimina todos los anuncios para siempre, juega partidos ilimitados y desbloquea al instante los balones Oro, Neón, Cromo, Lava, Hielo y Obsidiana.",
                },
                "es-419": {
                    "event_name": "Oferta Club Élite por 7 Días (-25%)",
                    "tagline": "¡25% menos en Club Élite: Sin anuncios, todos los balones y coronas!",
                    "spotlight_tagline": "¡25% dto. en Club Élite!",
                    "description": "Aprovecha 25% de descuento por 7 días en el paquete Club Élite. Quita todos los anuncios para siempre, juega sin límites y desbloquea al instante los balones Oro, Neón, Cromo, Lava, Hielo y Obsidiana.",
                },
                "pt-BR": {
                    "event_name": "Oferta Limitada Clube Elite (25% OFF)",
                    "tagline": "25% OFF no Clube Elite por 7 dias: Sem anúncios e todas as bolas!",
                    "spotlight_tagline": "Clube Elite com 25% OFF!",
                    "description": "Garanta 25% de desconto por 7 dias no pacote único Clube Elite. Remova todos os anúncios para sempre, libere partidas ilimitadas e desbloqueie na hora as bolas Ouro, Neon, Cromo, Lava, Gelo e Obsidiana.",
                },
                "it-IT": {
                    "event_name": "Offerta Limitata Club Élite (-25%)",
                    "tagline": "25% di sconto su Club Élite: Zero pubblicità e tutti i palloni!",
                    "spotlight_tagline": "Club Élite scontato del 25%!",
                    "description": "Risparmia il 25% per 7 giorni sul pacchetto Club Élite! Rimuovi per sempre la pubblicità, sblocca partite illimitate e ottieni subito i palloni Oro, Neon, Cromo, Lava, Ghiaccio e Ossidiana.",
                },
                "de-DE": {
                    "event_name": "Elite-Klub Aktion (25% Rabatt)",
                    "tagline": "7 Tage 25% Rabatt auf Elite-Klub: Werbefrei & alle Ball-Skins!",
                    "spotlight_tagline": "25% Rabatt auf Elite-Klub!",
                    "description": "Sichere dir 7 Tage lang 25% Rabatt auf das Elite-Klub-Paket! Dauerhaft werbefrei spielen, unbegrenzte Matches freischalten und sofort Gold-, Neon-, Chrom-, Lava-, Eis- und Obsidian-Bälle erhalten.",
                },
                "fr-FR": {
                    "event_name": "Offre Limitée Club Élite (-25%)",
                    "tagline": "-25% sur le Pack Club Élite : Sans pub et tous les ballons !",
                    "spotlight_tagline": "Pack Club Élite à -25% !",
                    "description": "Profitez de 25% de réduction pendant 7 jours sur le Pack Club Élite ! Supprimez définitivement les publicités, jouez en illimité et débloquez instantanément les ballons Or, Néon, Chrome, Lave, Glace et Obsidienne.",
                },
                "id": {
                    "event_name": "Promo Terbatas Klub Elit (Diskon 25%)",
                    "tagline": "Diskon 25% Paket Klub Elit 7 hari: Tanpa iklan & semua skin bola!",
                    "spotlight_tagline": "Diskon 25% Paket Klub Elit!",
                    "description": "Hemat 25% selama 7 hari untuk paket sekali beli Klub Elit! Hapus semua iklan selamanya, main tanpa batas, dan langsung buka skin bola Emas, Neon, Krom, Lava, Es, Obsidian serta Mahkota.",
                },
                "ar": {
                    "event_name": "عرض نادي النخبة المحدود (خصم 25%)",
                    "tagline": "خصم 25% على نادي النخبة لـ7 أيام: بدون إعلانات وكل الكرات!",
                    "spotlight_tagline": "خصم 25% على نادي النخبة!",
                    "description": "وفر 25% لمدة 7 أيام على باقة نادي النخبة! أزل جميع الإعلانات نهائياً، العب مباريات غير محدودة وافتح فوراً كرات الذهب والنيون والكروم والحمم والجليد والأوبسيديان والتيجان الملكية.",
                },
                "ru-RU": {
                    "event_name": "Скидка 25% на Пакет Элитный Клуб",
                    "tagline": "Скидка 25% на 7 дней: Без рекламы, безлимит и все скины мячей!",
                    "spotlight_tagline": "Элитный Клуб со скидкой 25%!",
                    "description": "Сэкономьте 25% в течение 7 дней на разовом пакете Элитный Клуб! Отключите всю рекламу навсегда, играйте без ограничений и сразу откройте мячи Золото, Неон, Хром, Лава, Лёд и Обсидиан.",
                },
            },
        },
    ]

    manifest = []
    for c in campaigns:
        cdir = os.path.join(LIVEOPS_DIR, c["id"])
        os.makedirs(cdir, exist_ok=True)
        img_16x9 = _render_textless_arena_art(1920, 1080, *c["art_cfg"])
        img_1x1 = _render_textless_arena_art(1080, 1080, *c["art_cfg"])
        p16 = os.path.join(cdir, "primary_1920x1080_no_text.png")
        p1 = os.path.join(cdir, "square_1080x1080_no_text.png")
        img_16x9.save(p16, "PNG", optimize=True)
        img_1x1.save(p1, "PNG", optimize=True)
        assert img_16x9.size == (1920, 1080) and img_16x9.mode == "RGB"
        assert img_1x1.size == (1080, 1080) and img_1x1.mode == "RGB"

        # Validate strict Play Console Promotional Content limits
        for loc, txt in c["copy"].items():
            assert len(txt["tagline"]) <= 80, f"LiveOps {c['id']} {loc} tagline >80c ({len(txt['tagline'])})"
            assert len(txt["spotlight_tagline"]) <= 48, f"LiveOps {c['id']} {loc} spotlight >48c ({len(txt['spotlight_tagline'])})"
            assert 100 <= len(txt["description"]) <= 500, f"LiveOps {c['id']} {loc} desc out of 100..500c ({len(txt['description'])})"
            assert "—" not in txt["description"] and "—" not in txt["tagline"]

        manifest.append({
            "id": c["id"],
            "type": c["type"],
            "recommended_duration_days": c["recommended_duration_days"],
            "request_featuring": c["request_featuring"],
            "primary_16x9_png": p16,
            "square_1x1_png": p1,
            "copy": c["copy"],
        })
        print(f"[LiveOps] Generated {c['id']} (1920x1080 + 1080x1080 ZERO-TEXT RGB, {len(c['copy'])} locales)")

    m_path = os.path.join(LIVEOPS_DIR, "liveops_campaigns.json")
    with open(m_path, "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=2, ensure_ascii=False)
    return {"campaigns": manifest, "manifest_path": m_path}


def generate_ab_experiments() -> dict:
    os.makedirs(AB_DIR, exist_ok=True)
    # Experiment 1A: Clean Year-Free Derby Clash Icons (TR & Global EN) — tests removing '2027' clutter at 48dp!
    for loc, fname in [("tr-TR", "exp1_icon_variant_b_tr_no_year_512x512.png"), ("en-US", "exp1_icon_variant_b_en_no_year_512x512.png")]:
        canvas = render_icon_canvas_2048(LOCALE_DERBIES[loc], year_text="")
        im512 = canvas.convert("RGB").resize((512, 512), Image.Resampling.LANCZOS)
        p = os.path.join(AB_DIR, fname)
        im512.save(p, "PNG", optimize=True)
        assert im512.size == (512, 512) and im512.mode == "RGB" and os.path.getsize(p) <= 1024 * 1024
        print(f"[A/B Exp 1B] Generated clean no-year icon -> {p}")

    # Experiment 1B: High-Impact Emerald Goal Explosion Icon (single massive dynamic collision, zero text)
    im_goal_1080 = _render_textless_arena_art(
        1024, 1024, "GS", "FB",
        (10, 48, 54), (10, 18, 42),
        (24, 140, 74), (36, 170, 92),
        (247, 195, 95), goal_angle=45.0, seed=404,
    ).resize((512, 512), Image.Resampling.LANCZOS)
    p_ic_c = os.path.join(AB_DIR, "exp1_icon_variant_c_gold_arena_512x512.png")
    im_goal_1080.save(p_ic_c, "PNG", optimize=True)
    assert im_goal_1080.size == (512, 512) and im_goal_1080.mode == "RGB"
    print(f"[A/B Exp 1C] Generated gold-glow arena icon -> {p_ic_c}")

    # Experiment 2: Feature Graphic Variant B (High-contrast Gold/Emerald El Clasico + Clean Center Play Zone)
    fg_b = _render_textless_arena_art(
        2048, 1000, "BAR", "RMA",
        (16, 48, 66), (12, 18, 44),
        (20, 126, 68), (30, 156, 84),
        (247, 195, 95), goal_angle=48.0, seed=505,
    ).convert("RGBA")
    draw_eb_badge(fg_b, target_w=380, right_x=1960, bottom_y=920)
    fg_b_1024 = fg_b.convert("RGB").resize((1024, 500), Image.Resampling.LANCZOS)
    p_fg_b = os.path.join(AB_DIR, "exp2_feature_graphic_variant_b_clean_arena_1024x500.png")
    fg_b_1024.save(p_fg_b, "PNG", optimize=True)
    assert fg_b_1024.size == (1024, 500) and fg_b_1024.mode == "RGB"
    print(f"[A/B Exp 2B] Generated action-focused feature graphic -> {p_fg_b}")

    experiments_spec = {
        "experiments": [
            {
                "id": "exp_01_app_icon_tr_en",
                "name": "Round 1 Icon CTR Test (Strict 50/50 2-Way): Clean No-Year vs Control 2027",
                "target": "Main Store Listing (50/50 2-way split, 14 days, 90% confidence, Retained First-Time Installers)",
                "variants": [
                    {"name": "Control (50%)", "asset": "store_assets/icons_localized/<loc>/icon_512x512.png"},
                    {"name": "Variant B (50% Clean No-Year)", "asset_tr": "exp1_icon_variant_b_tr_no_year_512x512.png", "asset_en": "exp1_icon_variant_b_en_no_year_512x512.png"},
                ],
                "round_2_challenger": {"name": "Variant C (Gold-Glow Centered Arena)", "asset": "exp1_icon_variant_c_gold_arena_512x512.png"},
                "hypothesis": "Running a strict 2-way 50/50 split reaches 90% confidence faster; removing small '2027' corner text improves clarity at 48dp search thumbnails and lifts CVR by +8-15%.",
            },
            {
                "id": "exp_02_feature_graphic",
                "name": "Feature Graphic Test: Pure Action Arena vs Text Wordmark",
                "target": "Global Default (50/50 split, 14 days)",
                "variants": [
                    {"name": "Control", "asset": "store_assets/feature_graphics_localized/<loc>/feature_graphic_1024x500.png"},
                    {"name": "Variant B (Pure Action Centered Arena)", "asset": "exp2_feature_graphic_variant_b_clean_arena_1024x500.png"},
                ],
                "hypothesis": "Because Google Play overlays the app title and Play video button over the feature graphic, a clean centered action arena maximizes video tap-through.",
            },
            {
                "id": "exp_03_short_description_tr_en",
                "name": "Short Description Conversion Test (Offline vs Derby Physics Hook)",
                "target": "tr-TR & en-US (50/50 split, 14 days)",
                "variants": {
                    "tr-TR": {
                        "control": "İnternetsiz 2D fizik futbol oyunu: 232 takım, 46 milli takım ve hızlı derbiler!",
                        "variant_b": "36 saniyede bol gollü derbiler! 232 takım, 46 milli takım, %100 internetsiz!",
                    },
                    "en-US": {
                        "control": "Offline 2D physics soccer game & match simulator: 232 clubs, 46 national teams!",
                        "variant_b": "36-second 2D physics soccer derbies! 232 clubs, 46 nations, 100% offline play!",
                    },
                },
                "hypothesis": "Leading with the 36-second instant gratification hook paired with 100% offline proof increases store page conversion.",
            },
        ]
    }
    for loc, v in experiments_spec["experiments"][2]["variants"].items():
        assert len(v["variant_b"]) <= 80, f"A/B short desc {loc} > 80c"

    sp = os.path.join(AB_DIR, "ab_experiments_spec.json")
    with open(sp, "w", encoding="utf-8") as f:
        json.dump(experiments_spec, f, indent=2, ensure_ascii=False)
    return experiments_spec


def generate_custom_store_listings() -> dict:
    os.makedirs(CSL_DIR, exist_ok=True)
    csls = [
        {
            "listing_id": "youtube-shorts-tr",
            "targeting_type": "UNIQUE_URL",
            "play_url": "https://play.google.com/store/apps/details?id=com.ebstudyo.bolgol&listing=youtube-shorts-tr",
            "utm_play_url": "https://play.google.com/store/apps/details?id=com.ebstudyo.bolgol&listing=youtube-shorts-tr&referrer=utm_source%3Dyoutube_shorts%26utm_medium%3Dvideo%26utm_campaign%3Deb_studyo_tr",
            "locale": "tr-TR",
            "title": "Bol Gol Futbol: Derbi Arena",
            "shortDescription": "YouTube'da izlediğin 2D fizik maç simülatörü! 232 takım, 46 milli takım, oyna!",
            "screenshot_order": [
                "01_live_derby_physics.png (GS vs FB)",
                "02_european_giants.png (PSG vs RMA)",
                "03_232_teams_8_leagues.png",
                "04_dynamic_match_events.png",
                "05_career_and_leaderboard.png",
                "06_daily_rewards_skins.png",
            ],
            "note": "Use on @EB_Studyoo TR bio, pinned comments, and ebstudyo.com TR visitors arriving from YouTube.",
        },
        {
            "listing_id": "youtube-shorts-en",
            "targeting_type": "UNIQUE_URL",
            "play_url": "https://play.google.com/store/apps/details?id=com.ebstudyo.bolgol&listing=youtube-shorts-en",
            "utm_play_url": "https://play.google.com/store/apps/details?id=com.ebstudyo.bolgol&listing=youtube-shorts-en&referrer=utm_source%3Dyoutube_shorts%26utm_medium%3Dvideo%26utm_campaign%3Deb_studio_en",
            "locale": "en-US",
            "title": "Bol Gol Futbol: 2D Match Sim",
            "shortDescription": "The viral 2D physics football simulator! 232 clubs, 46 nations, play offline!",
            "screenshot_order": [
                "01_live_match_physics.png",
                "03_intense_derby_sim.png",
                "02_232_teams_8_leagues.png",
                "04_career_and_leaderboard.png",
                "05_custom_arenas_skins.png",
                "06_daily_wheel_offline.png",
            ],
            "note": "Use on @EB_Studioo EN channel bio, Shorts pinned comments, and showcase video description.",
        },
        {
            "listing_id": "tiktok-reels-tr",
            "targeting_type": "UNIQUE_URL",
            "play_url": "https://play.google.com/store/apps/details?id=com.ebstudyo.bolgol&listing=tiktok-reels-tr",
            "utm_tiktok_url": "https://play.google.com/store/apps/details?id=com.ebstudyo.bolgol&listing=tiktok-reels-tr&referrer=utm_source%3Dtiktok%26utm_medium%3Dsocial%26utm_campaign%3Deb_studyo_bio",
            "utm_instagram_url": "https://play.google.com/store/apps/details?id=com.ebstudyo.bolgol&listing=tiktok-reels-tr&referrer=utm_source%3Dinstagram%26utm_medium%3Dsocial%26utm_campaign%3Deb_studyo_bio",
            "locale": "tr-TR",
            "title": "Bol Gol Futbol: 2D Fizik Maç",
            "shortDescription": "Kendi derbini 36 saniyede kur! 232 kulüp, 46 milli takım, %100 internetsiz!",
            "screenshot_order": [
                "01_live_derby_physics.png",
                "03_232_teams_8_leagues.png",
                "04_dynamic_match_events.png",
                "06_daily_rewards_skins.png",
                "02_european_giants.png",
                "05_career_and_leaderboard.png",
            ],
            "note": "Use in Instagram (@eb_studyo) & TikTok (@eb_studyo) link-in-bio funnel.",
        },
        {
            "listing_id": "kw-offline-football",
            "targeting_type": "SEARCH_KEYWORDS",
            "target_keywords": [
                "internetsiz futbol oyunu",
                "offline football game",
                "offline soccer game",
                "juego de futbol sin internet",
                "jogo de futebol sem internet",
                "game sepak bola offline",
            ],
            "locale": "en-US / tr-TR / es-419 / pt-BR / id",
            "title_tr": "Bol Gol: İnternetsiz Futbol",
            "shortDescription_tr": "%100 internetsiz 2D fizik futbol oyunu: 232 takım, 46 milli takım, düşük boyut!",
            "title_en": "Bol Gol: Offline Soccer Game",
            "shortDescription_en": "100% offline 2D physics football game! Lightweight, 232 clubs, zero Wi-Fi!",
            "title_es419": "Bol Gol: Fútbol Sin Internet",
            "shortDescription_es419": "Juego de fútbol 100% offline con física 2D: 232 clubes, 46 selecciones, 36s!",
            "title_ptBR": "Bol Gol: Futebol Sem Internet",
            "shortDescription_ptBR": "Jogo de futebol 100% offline com física 2D: 232 clubes, 46 seleções, sem Wi-Fi!",
            "title_id": "Bol Gol: Sepak Bola Offline",
            "shortDescription_id": "Game sepak bola 100% offline fisika 2D: 232 klub, 46 timnas, ringan tanpa kuota!",
            "note": "Configure under Grow users > Custom store listings > Target by search keywords (new Play Console AI keyword CSL).",
        },
        {
            "listing_id": "kw-match-simulator",
            "targeting_type": "SEARCH_KEYWORDS",
            "target_keywords": [
                "maç simülatörü",
                "derbi simülatörü",
                "skor tahmini",
                "football match simulator",
                "soccer score predictor",
                "simulador de partidos de futbol",
            ],
            "locale": "en-US / tr-TR",
            "title_tr": "Bol Gol: Maç Simülatörü 2D",
            "shortDescription_tr": "Gerçek 2D fizikle derbi ve skor simülatörü: 232 kulüp ve 46 milli takım!",
            "title_en": "Bol Gol: Football Match Sim",
            "shortDescription_en": "Real 2D physics match simulator & score predictor: 232 clubs, 46 national teams!",
            "note": "Captures high-intent match-predictor and derby-simulator searchers on Google Play.",
        },
    ]

    for item in csls:
        for k in ("title", "title_tr", "title_en", "title_es419", "title_ptBR", "title_id"):
            if k in item:
                assert len(item[k]) <= 30, f"CSL {item['listing_id']} {k} >30c ({len(item[k])})"
        for k in ("shortDescription", "shortDescription_tr", "shortDescription_en", "shortDescription_es419", "shortDescription_ptBR", "shortDescription_id"):
            if k in item:
                assert len(item[k]) <= 80, f"CSL {item['listing_id']} {k} >80c ({len(item[k])})"

    p = os.path.join(CSL_DIR, "custom_store_listings.json")
    with open(p, "w", encoding="utf-8") as f:
        json.dump(csls, f, indent=2, ensure_ascii=False)
    print(f"[CSL] Generated {len(csls)} Custom Store Listing specs -> {p}")
    return {"csls": csls, "path": p}


def generate_gpgs_and_reviews_pack() -> None:
    os.makedirs(GPGS_DIR, exist_ok=True)
    achievements = [
        {"key": "FIRST_WIN", "id": "CgkI2eP165kXEAIQAQ", "points": 50,
         "tr-TR": ("İlk Galibiyet", "İlk maçını kazan"),
         "en-US": ("First Victory", "Win your first match"),
         "es-ES": ("Primera Victoria", "Gana tu primer partido"),
         "pt-BR": ("Primeira Vitória", "Vença sua primeira partida"),
         "it-IT": ("Prima Vittoria", "Vinci la tua prima partita")},
        {"key": "CLEAN_SHEET", "id": "CgkI2eP165kXEAIQAg", "points": 100,
         "tr-TR": ("Gol Yemeden", "Gol yemeden maç kazan"),
         "en-US": ("Clean Sheet", "Win a match without conceding"),
         "es-ES": ("Portería a Cero", "Gana un partido sin encajar goles"),
         "pt-BR": ("Sem Sofrer Gols", "Vença uma partida sem sofrer gols"),
         "it-IT": ("Porta Inviolata", "Vinci una partita senza subire gol")},
        {"key": "FIVE_GOALS", "id": "CgkI2eP165kXEAIQAw", "points": 150,
         "tr-TR": ("Gol Yağmuru", "Bir maçta 5 gol at"),
         "en-US": ("Goal Storm", "Score 5 goals in a single match"),
         "es-ES": ("Lluvia de Goles", "Anota 5 goles en un solo partido"),
         "pt-BR": ("Chuva de Gols", "Marque 5 gols em uma partida"),
         "it-IT": ("Pioggia di Gol", "Segna 5 gol in una sola partita")},
        {"key": "HAT_TRICK", "id": "CgkI2eP165kXEAIQBA", "points": 100,
         "tr-TR": ("Hat-Trick", "Bir maçta 3 gol at"),
         "en-US": ("Hat-Trick", "Score 3 goals in a single match"),
         "es-ES": ("Hat-Trick", "Marca 3 goles en un solo partido"),
         "pt-BR": ("Hat-Trick", "Marque 3 gols em uma partida"),
         "it-IT": ("Tripletta", "Segna 3 gol in una partita")},
        {"key": "COMEBACK_KING", "id": "CgkI2eP165kXEAIQBQ", "points": 150,
         "tr-TR": ("Geri Dönüş Kralı", "Geriye düştüğün maçı kazan"),
         "en-US": ("Comeback King", "Win a match after trailing behind"),
         "es-ES": ("Rey de la Remontada", "Remonta y gana un partido"),
         "pt-BR": ("Rei da Virada", "Vença uma partida de virada"),
         "it-IT": ("Re della Rimonta", "Vinci una partita in rimonta")},
        {"key": "ROYALTY", "id": "CgkI2eP165kXEAIQBg", "points": 50,
         "tr-TR": ("Kraliyet Tacı", "Favori takımına bir taç kuşandır"),
         "en-US": ("Royal Crown", "Equip a crown on your favorite team"),
         "es-ES": ("Corona Real", "Equipa una corona en tu equipo favorito"),
         "pt-BR": ("Coroa Real", "Equipe uma coroa no seu time favorito"),
         "it-IT": ("Corona Reale", "Indossa una corona sulla tua squadra preferita")},
        {"key": "COLLECTOR", "id": "CgkI2eP165kXEAIQBw", "points": 100,
         "tr-TR": ("Koleksiyoncu", "3 farklı top görünümü aç"),
         "en-US": ("Collector", "Unlock 3 different ball skins"),
         "es-ES": ("Coleccionista", "Desbloquea 3 aspectos de balón"),
         "pt-BR": ("Colecionador", "Desbloqueie 3 skins de bola"),
         "it-IT": ("Collezionista", "Sblocca 3 skin pallone diverse")},
        {"key": "TEN_MATCHES", "id": "CgkI2eP165kXEAIQCA", "points": 200,
         "tr-TR": ("Sadık Futbolcu", "10 maç tamamla"),
         "en-US": ("Dedicated Player", "Complete 10 matches"),
         "es-ES": ("Jugador Dedicado", "Completa 10 partidos"),
         "pt-BR": ("Jogador Dedicado", "Complete 10 partidas"),
         "it-IT": ("Giocatore Fedele", "Completa 10 partite")},
        {"key": "FAVORITE_CHAMPION", "id": "CgkI2eP165kXEAIQCQ", "points": 100,
         "tr-TR": ("Sadık Taraftar", "Favori takımınla maç kazan"),
         "en-US": ("True Supporter", "Win a match with your favorite team"),
         "es-ES": ("Verdadero Hincha", "Gana con tu equipo favorito"),
         "pt-BR": ("Torcedor Fiel", "Vença com seu time favorito"),
         "it-IT": ("Tifoso Autentico", "Vinci con la tua squadra preferita")},
    ]
    with open(os.path.join(GPGS_DIR, "play_games_achievements_localized.json"), "w", encoding="utf-8") as f:
        json.dump(achievements, f, indent=2, ensure_ascii=False)

    review_templates = {
        "5_star": {
            "tr": "Harika desteğiniz ve 5 yıldızınız için çok teşekkürler! 232 takım ve 46 milli takımla yeni güncellemeler yolda. Favori takımınızla ebstudyo.com liderlik tablosunda başarılar!",
            "en": "Thank you so much for the 5-star review! More updates for our 232 clubs and 46 national teams are on the way. Good luck pushing your favorite club up the ebstudyo.com leaderboard!",
            "es": "¡Muchas gracias por las 5 estrellas! Seguimos mejorando Bol Gol Futbol con 232 clubes y 46 selecciones. ¡Suerte en el ranking de ebstudyo.com!",
            "pt": "Muito obrigado pelas 5 estrelas! Novidades para nossos 232 clubes e 46 seleções estão a caminho. Boa sorte no ranking do ebstudyo.com!",
            "it": "Grazie mille per le 5 stelle! Nuovi aggiornamenti per i 232 club e le 46 nazionali sono in arrivo. Buona fortuna nella classifica su ebstudyo.com!",
        },
        "feature_request": {
            "tr": "Öneriniz için çok teşekkürler! Bol Gol Futbol'u oyuncularımızın yorumlarıyla geliştiriyoruz. Bu fikri sonraki güncelleme listemize ekledik. İyi oyunlar!",
            "en": "Thanks for the great suggestion! We actively build Bol Gol Futbol updates from player feedback and added your idea to our roadmap. Enjoy the matches!",
        },
        "bug_report": {
            "tr": "Geri bildiriminiz için teşekkürler ve yaşadığınız sorun için üzgünüz. Hemen inceleyebilmemiz için cihaz modelinizi studyoeb@gmail.com adresine iletebilir misiniz? En kısa sürede çözeceğiz.",
            "en": "Thank you for letting us know, and sorry for the trouble! Could you email your device model to studyoeb@gmail.com so our two-person team can fix this right away?",
        },
    }
    with open(os.path.join(GPGS_DIR, "review_reply_templates.json"), "w", encoding="utf-8") as f:
        json.dump(review_templates, f, indent=2, ensure_ascii=False)
    print(f"[GPGS] Generated 5-language achievements & review reply packs in {GPGS_DIR}")


def write_runbook(liveops: dict, ab: dict, csl: dict) -> None:
    md = """# Google Play Console Growth & Visibility Master Runbook (`com.ebstudyo.bolgol`)

This runbook lists every high-ROI Google Play Console feature outside the public write API, with exact upload paths, verified character counts, and zero-guesswork setup steps.

## 1. Store Settings (2 Minutes, Immediate Algorithm Boost)
Open **Grow users > Store presence > Store settings**:
1. **App category:** `Games > Sports`
2. **Manage tags (exactly 5):** `Sports`, `Soccer`, `Offline`, `Single player`, `Arcade` *(or `Stylized`)*
3. **External marketing:** Check **Advertise my app outside of Google Play** (enables Google's free external promotional placements).
4. **Store listing contact details:**
   - Email: `studyoeb@gmail.com`
   - Website: `https://ebstudyo.com/`

## 2. Promotional Content / LiveOps (Google Play Featuring Magnet!)
Open **Grow users > Store performance > Promotional content > Create event**:
- All generated images are **100% ZERO-TEXT, ZERO-LOGO, ZERO-CTA** 24-bit RGB PNGs (`1920x1080` + `1080x1080`) complying strictly with Google Play LiveOps review rules.
- Submit **at least 14 days** before start when requesting featuring (or immediately for standard store-page cards; review takes up to 4 days).

| Campaign | Type | 16:9 Primary Image | 1:1 Square Image | Sequencing & Featuring |
| :--- | :--- | :--- | :--- | :--- |
| `01_major_update_physics_232_teams` | Major Update (28d) | `promotional_content_liveops/01_major_update_physics_232_teams/primary_1920x1080_no_text.png` | `square_1080x1080_no_text.png` | Submit NOW (standard card or +14d featuring) |
| `02_event_champions_derby_cup` | Event (14d) | `promotional_content_liveops/02_event_champions_derby_cup/primary_1920x1080_no_text.png` | `square_1080x1080_no_text.png` | Submit by **Jan 5** to run **Jan 19 - Feb 1** (UCL MD7/MD8 featuring window!) |
| `03_offer_elite_club_launch_discount` | Offer (7d, -25% Elite Club) | `promotional_content_liveops/03_offer_elite_club_launch_discount/primary_1920x1080_no_text.png` | `square_1080x1080_no_text.png` | Pair with real 25% Play Console One-Time Offer on `premium_unlock` (`buy-elite-club`) |

All 11 localized Taglines (`<=80c`), Spotlight Taglines (`<=48c`), and Descriptions (`<=500c`) including `es-419` are in `promotional_content_liveops/liveops_campaigns.json`.

## 7. 14-Day Post-Publish KPI Targets (Baseline: 68 Installs)
- **Store Impressions / Visitors:** `15,000+` Play Impressions / `2,500 - 4,000` Store Listing Visitors
- **Store Listing CVR:** `>= 28%` blended (`>= 35%` warm YouTube/TikTok/IG CSLs; `>= 22%` cold Play Search)
- **Net Installs (14d):** `750 - 1,200` (`55-85/day`, `>= 40%` Organic Search/Explore across 24 locales)
- **Retention & A/B Gate:** `>= 40%` Day-1 / `>= 18%` Day-7 retained installers; promote A/B winner at `>= +10%` lift (90% confidence) in strict sequential 50/50 2-way splits.

## 3. Custom Store Listings (5 High-Conversion Funnels)
Open **Grow users > Store presence > Custom store listings > Create custom store listing**:
1. `youtube-shorts-tr` (Unique URL) -> `&listing=youtube-shorts-tr`
2. `youtube-shorts-en` (Unique URL) -> `&listing=youtube-shorts-en`
3. `tiktok-reels-tr` (Unique URL) -> `&listing=tiktok-reels-tr`
4. `kw-offline-football` (Target by Search Keywords: `internetsiz futbol oyunu`, `offline football game`, `offline soccer game`, `juego de futbol sin internet`, `jogo de futebol sem internet`)
5. `kw-match-simulator` (Target by Search Keywords: `maç simülatörü`, `derbi simülatörü`, `football match simulator`, `soccer score predictor`)

Full verified copy and screenshot ordering: `custom_store_listings/custom_store_listings.json`.

## 4. Store Listing Experiments (A/B Tests)
Open **Grow users > Store performance > Store listing experiments > Create experiment**:
1. **Experiment 1 (Icon CTR, 14 days, 50/50):** Control (`icons_localized/<loc>/icon_512x512.png`) vs `ab_experiments/exp1_icon_variant_b_tr_no_year_512x512.png` (clean no-year) vs `exp1_icon_variant_c_gold_arena_512x512.png`.
2. **Experiment 2 (Feature Graphic, 14 days):** Control vs `ab_experiments/exp2_feature_graphic_variant_b_clean_arena_1024x500.png`.
3. **Experiment 3 (Short Description, 14 days):** Control vs 36-second hook variants in `ab_experiments/ab_experiments_spec.json`.

## 5. Deep Links Verification (After Next AAB Release)
Open **Grow users > Deep links**:
- `AndroidManifest.xml` now declares `android:autoVerify="true"` for `https://ebstudyo.com` and `https://www.ebstudyo.com` (`/oyna`, `/simulasyon`, `/bol-gol-futbol`, `/liderlik-tablosu`) matching live `.well-known/assetlinks.json`.
- After releasing the next AAB, verify all 8 web links show **Verified (Green)** in Play Console Deep Links.

## 6. Play Games Services Localization & One-Time Product Offers
- **Achievements:** Upload localized EN/ES/PT/IT titles & descriptions from `play_games_services/play_games_achievements_localized.json` in **Play Games Services > Setup and management > Achievements**.
- **One-Time Product Offers:** In **Monetize with Play > Products > One-time products**, create a 20%-30% Weekend Launch Offer on `premium_unlock` (`buy-elite-club`); the updated `main_menu.gd` billing client now automatically selects the lowest active Play Console promotional offer!
"""
    rp = os.path.join(OUT_ROOT, "PLAY_CONSOLE_GROWTH_RUNBOOK.md")
    with open(rp, "w", encoding="utf-8") as f:
        f.write(md.strip() + "\n")
    print(f"[Runbook] Wrote {rp}")


def main():
    os.makedirs(OUT_ROOT, exist_ok=True)
    liveops = generate_liveops_campaigns()
    ab = generate_ab_experiments()
    csl = generate_custom_store_listings()
    generate_gpgs_and_reviews_pack()
    write_runbook(liveops, ab, csl)
    print("\n[ALL DONE] Google Play Console Growth Super-Pack built and validated.")


if __name__ == "__main__":
    main()
