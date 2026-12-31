"""
Adversarial QA validator for Google Play ASO store listings (15 Play-supported locales).
Enforces Google Play character limits, metadata policy (no promo/pricing words in title),
antislop copywriting rules, accurate game counts, and mutual web-to-app cross-promotion links.
"""
import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASO_PATH = os.path.join(ROOT, "store_assets", "aso_listings.json")

EXPECTED_LOCALES = {
    "tr-TR", "en-US", "en-GB", "en-IN", "es-ES", "es-419", "es-US",
    "pt-BR", "pt-PT", "it-IT", "de-DE", "fr-FR", "id", "ar", "nl-NL", "ru-RU",
    "az-AZ", "pl-PL", "vi", "th", "hi-IN", "ms", "ja-JP", "ko-KR",
}

BANNED_BUZZWORDS = [
    "seamless", "revolutionary", "cutting-edge", "cutting edge", "next-generation",
    "next generation", "game-changer", "game changer", "elevate", "unlock the power",
    "delve", "testament", "pivotal moment", "world-class"
]

BANNED_TITLE_PROMO_TOKENS = [
    "free", "ücretsiz", "gratis", "grátis", "gratuit", "مجانية",
    "бесплатно", "bepul", "#1", "best"
]


def main():
    assert os.path.exists(ASO_PATH), f"Missing {ASO_PATH}"
    with open(ASO_PATH, "r", encoding="utf-8") as f:
        data = json.load(f)

    assert data.get("package_name") == "com.ebstudyo.bolgol", "Package name mismatch"
    assert "promo_video_url" not in data, "Global promo_video_url is forbidden; use per-locale promo_video_urls"
    promo_map = data.get("promo_video_urls", {})
    assert "default" not in promo_map, "promo_video_urls must not have a default fallback"
    assert set(promo_map.keys()) == {"en-US", "en-GB", "en-IN"}, (
        f"Promo video must ONLY be set on EN locales (en-US, en-GB, en-IN), got {sorted(promo_map.keys())}"
    )
    for v_loc, v_url in promo_map.items():
        assert v_url == "https://www.youtube.com/watch?v=ujeYp2FrSlg", f"Unexpected video URL on {v_loc}: {v_url}"
    locales = data.get("locales", {})
    assert set(locales.keys()) == EXPECTED_LOCALES, f"Locale mismatch: {set(locales.keys())} != {EXPECTED_LOCALES}"

    for lang, item in locales.items():
        assert "short_description" not in item, f"{lang} still contains deprecated snake_case 'short_description' key"

        title = item["title"]
        short_d = item["shortDescription"]
        full_d = item["fullDescription"]

        assert 10 <= len(title) <= 30, f"{lang} title out of range ({len(title)}/30): {title}"
        assert 40 <= len(short_d) <= 80, f"{lang} shortDescription out of range ({len(short_d)}/80): {short_d}"
        assert 900 <= len(full_d) <= 4000, f"{lang} fullDescription out of range ({len(full_d)}/4000)"

        title_low = title.lower()
        for token in BANNED_TITLE_PROMO_TOKENS:
            if token == "#1":
                assert token not in title_low, f"{lang} title violates Play policy with promo token '{token}': {title}"
            else:
                assert not re.search(rf"(?<!\w){re.escape(token)}(?!\w)", title_low), (
                    f"{lang} title violates Play policy with promo/pricing token '{token}': {title}"
                )

        combined = f"{title}\n{short_d}\n{full_d}"
        assert "—" not in combined, f"{lang} contains forbidden em-dash"
        assert "--" not in combined, f"{lang} contains forbidden double-hyphen"

        low = combined.lower()
        for bw in BANNED_BUZZWORDS:
            assert bw not in low, f"{lang} contains banned AI buzzword '{bw}'"

        assert "232" in combined, f"{lang} missing verified 232 team count"
        assert "46" in combined, f"{lang} missing verified 46 national team count"
        assert "ebstudyo.com/liderlik-tablosu" in full_d, f"{lang} missing leaderboard web funnel"
        assert "ebstudyo.com/simulasyon" in full_d, f"{lang} missing simulator web funnel"
        assert "ebstudyo.com/canli" in full_d, f"{lang} missing live web funnel"

    print(f"[PASS] All {len(locales)} ASO locales verified (limits, Play policy, antislop, facts, web bridge).")


if __name__ == "__main__":
    main()
