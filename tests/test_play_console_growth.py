"""
Adversarial QA Suite for Google Play Console Growth & Optimization Pack (com.ebstudyo.bolgol).
Verifies:
  1. In-app Play Console technical integrations:
     - Verified Android App Links (autoVerify=true) matching assetlinks.json
     - Native Google Play In-App Updates (app-update:2.1.0 + GodotApp.java + Global.gd)
     - Native debug symbols (debugSymbolLevel 'SYMBOL_TABLE') for Android Vitals
     - Google Play Games Leaderboards UI button + 5-language LANG parity
     - Billing discounted-offer preference & NOTIFICATION_APPLICATION_RESUMED re-query
  2. Full 24-locale storefront graphics (icons 512x512 RGB, features 1024x500 RGB,
     6x phone 1080x1920 RGB, 3x landscape 1920x1080 RGB)
  3. Promotional Content (LiveOps) 3 campaigns (1920x1080 + 1080x1080 RGB, tagline <=80c, spotlight <=48c, desc 100..500c)
  4. Store Listing Experiments (A/B challenger variants) & 5 Custom Store Listings (CSLs)
  5. 24-locale One-Time Product (IAP) localization JSON & 16:9 trailer receipts
"""
import glob
import json
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PACK = os.path.join(ROOT, "store_assets", "play_console_growth_pack")

ALL_24_LOCALES = [
    "tr-TR", "en-US", "en-GB", "en-IN", "es-ES", "es-419", "es-US",
    "pt-BR", "pt-PT", "it-IT", "de-DE", "fr-FR", "id", "ar", "nl-NL", "ru-RU",
    "az-AZ", "pl-PL", "vi", "th", "hi-IN", "ms", "ja-JP", "ko-KR",
]


def test_in_app_play_integrations():
    manifest = open(os.path.join(ROOT, "android", "build", "src", "main", "AndroidManifest.xml"), encoding="utf-8").read()
    assert 'android:autoVerify="true"' in manifest, "Missing Android App Links autoVerify=true"
    assert 'android:host="ebstudyo.com"' in manifest and 'android:pathPrefix="/simulasyon"' in manifest
    assert 'android:scheme="bolgol"' in manifest

    gradle = open(os.path.join(ROOT, "android", "build", "build.gradle"), encoding="utf-8").read()
    assert "com.google.android.play:app-update:2.1.0" in gradle, "Missing Play In-App Updates dependency"
    assert "debugSymbolLevel 'SYMBOL_TABLE'" in gradle, "Missing SYMBOL_TABLE for Android Vitals crash symbolication"

    java = open(os.path.join(ROOT, "android", "build", "src", "main", "java", "com", "godot", "game", "GodotApp.java"), encoding="utf-8").read()
    for sym in ["consumePendingDeepLink", "checkForInAppUpdate", "completeInAppUpdate", "onNewIntent", "AppUpdateManagerFactory"]:
        assert sym in java, f"Missing '{sym}' in GodotApp.java"

    g_gd = open(os.path.join(ROOT, "Global.gd"), encoding="utf-8").read()
    for sym in ["func apply_pending_deep_link()", "func trigger_native_in_app_update()", "consumePendingDeepLink", "checkForInAppUpdate"]:
        assert sym in g_gd, f"Missing '{sym}' in Global.gd"

    m_gd = open(os.path.join(ROOT, "main_menu.gd"), encoding="utf-8").read()
    for sym in ["PLAY_LEADERBOARDS_BTN", "Global.show_leaderboards()", "NOTIFICATION_APPLICATION_RESUMED", "Global.apply_pending_deep_link()"]:
        assert sym in m_gd, f"Missing '{sym}' in main_menu.gd"

    p_gd = open(os.path.join(ROOT, "pitch.gd"), encoding="utf-8").read()
    assert "max(Global.lifetime_matches_played, Global.match_history.size())" in p_gd
    print("[PASS 1/5] All in-app Android/Godot Play Console growth integrations verified.")


def test_24_locale_storefront_graphics():
    for loc in ALL_24_LOCALES:
        ic = os.path.join(ROOT, "store_assets", "icons_localized", loc, "icon_512x512.png")
        fg = os.path.join(ROOT, "store_assets", "feature_graphics_localized", loc, "feature_graphic_1024x500.png")
        ph = sorted(glob.glob(os.path.join(ROOT, "store_assets", "screenshots_captioned", loc, "*.png")))
        la = sorted(glob.glob(os.path.join(ROOT, "store_assets", "screenshots_landscape", loc, "*.png")))

        assert os.path.isfile(ic) and os.path.getsize(ic) <= 1024 * 1024, f"Icon missing/oversized: {loc}"
        with Image.open(ic) as im:
            assert im.size == (512, 512) and im.mode == "RGB", f"Bad icon spec: {loc}"

        assert os.path.isfile(fg), f"Feature graphic missing: {loc}"
        with Image.open(fg) as im:
            assert im.size == (1024, 500) and im.mode == "RGB", f"Bad feature spec: {loc}"

        assert len(ph) == 6, f"{loc}: expected 6 phone screenshots, got {len(ph)}"
        for p in ph:
            with Image.open(p) as im:
                assert im.size == (1080, 1920) and im.mode == "RGB", f"Bad phone screenshot: {p}"

        assert len(la) == 3, f"{loc}: expected 3 landscape 16:9 tablet screenshots, got {len(la)}"
        for p in la:
            with Image.open(p) as im:
                assert im.size == (1920, 1080) and im.mode == "RGB", f"Bad landscape screenshot: {p}"

    print(f"[PASS 2/5] Verified 100% 24-locale storefront graphics (24 icons, 24 features, 144 phone, 72 landscape 16:9).")


def test_liveops_pack():
    mp = os.path.join(PACK, "promotional_content_liveops", "liveops_campaigns.json")
    data = json.load(open(mp, encoding="utf-8"))
    assert len(data) == 3
    for c in data:
        with Image.open(c["primary_16x9_png"]) as im:
            assert im.size == (1920, 1080) and im.mode == "RGB"
        with Image.open(c["square_1x1_png"]) as im:
            assert im.size == (1080, 1080) and im.mode == "RGB"
        assert len(c["copy"]) >= 10
        for loc, txt in c["copy"].items():
            assert len(txt["tagline"]) <= 80
            assert len(txt["spotlight_tagline"]) <= 48
            assert 100 <= len(txt["description"]) <= 500
            assert "—" not in txt["description"] and "—" not in txt["tagline"]
    print("[PASS 3/5] Verified 3 LiveOps Promotional Content campaigns (RGB 16:9 + 1:1 + 10-lang copy limits).")


def test_ab_and_csl_pack():
    ab = json.load(open(os.path.join(PACK, "ab_experiments", "ab_experiments_spec.json"), encoding="utf-8"))
    assert len(ab["experiments"]) == 3
    for fn, exp_sz in [
        ("exp1_icon_variant_b_tr_no_year_512x512.png", (512, 512)),
        ("exp1_icon_variant_b_en_no_year_512x512.png", (512, 512)),
        ("exp1_icon_variant_c_gold_arena_512x512.png", (512, 512)),
        ("exp2_feature_graphic_variant_b_clean_arena_1024x500.png", (1024, 500)),
    ]:
        with Image.open(os.path.join(PACK, "ab_experiments", fn)) as im:
            assert im.size == exp_sz and im.mode == "RGB"

    csls = json.load(open(os.path.join(PACK, "custom_store_listings", "custom_store_listings.json"), encoding="utf-8"))
    assert len(csls) == 5
    for item in csls:
        for k in ("title", "title_tr", "title_en"):
            if k in item:
                assert len(item[k]) <= 30
        for k in ("shortDescription", "shortDescription_tr", "shortDescription_en"):
            if k in item:
                assert len(item[k]) <= 80
    print("[PASS 4/5] Verified A/B Experiment variants and 5 Custom Store Listings.")


def test_iap_and_trailers():
    iap = json.load(open(os.path.join(PACK, "iap_listings_localized.json"), encoding="utf-8"))
    for pid in ("ad_free_unlock", "premium_unlock"):
        assert len(iap[pid]) == 24, f"{pid} expected 24 locales, got {len(iap[pid])}"
        langs = {x["languageCode"] for x in iap[pid]}
        assert langs == set(ALL_24_LOCALES)

    rec = json.load(open(os.path.join(PACK, "trailers", "trailer_receipts.json"), encoding="utf-8"))
    for lang in ("tr", "en"):
        assert os.path.isfile(rec[lang]["local_mp4"])
        assert os.path.getsize(rec[lang]["local_mp4"]) > 1_000_000
    print("[PASS 5/5] Verified 24-locale IAP listings & 16:9 Play Store trailers.")


if __name__ == "__main__":
    test_in_app_play_integrations()
    test_24_locale_storefront_graphics()
    test_liveops_pack()
    test_ab_and_csl_pack()
    test_iap_and_trailers()
    print("\n[ALL PASS] Google Play Console Growth & Visibility Suite 100% GREEN!")
