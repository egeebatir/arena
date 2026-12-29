# Google Play Console Growth & Visibility Master Runbook (`com.ebstudyo.bolgol`)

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
