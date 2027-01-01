# EB Stüdyo - 2-Month Master Goal (2026-12-13 -> 2027-02-13)

Every agent, subagent, feature, release, video, and web update in this ecosystem MUST serve these concrete 60-day targets:
1. **3 Live Apps on Google Play Store:** `Bol Gol Futbol` (live) + `DashDog` (launch & scale) + `App #3` (fast-ship validated MVP).
2. **30,000+ Total Downloads** across all 3 Google Play Store apps (organic multi-locale ASO + Shorts/Reels/TikTok arbitrage + 7/24 live stream + web/portal funnels).
3. **Locked Social Routine & Critical Engagement:** Daily predictable cadence across **YouTube Shorts (`@EB_Studyoo` TR & `@EB_Studioo` EN), Instagram Reels (`@eb_studyo`), TikTok (`@eb_studyo` / `@dashdog_sim`)** + 7/24 Live Streams + multi-format viral hooks (36s sim, 18s fast-cut goals, Build-in-Public Day X series, DashDog 60Hz cockpit demos, comment-keyword CTAs).
4. **Web Authority (`ebstudyo.com`):** Multi-app studio positioning (`/oyunlar/`, `/dashdog/`, `/bol-gol-futbol/`), AI-search readiness (`/llms.txt`, `/llms-full.txt`, full JSON-LD), expanding SEO pages, AdSense readiness, and hardened API/data security.
5. **$100+/Week Revenue** (~$430+/month combined across AdMob, Google Play IAPs, DashDog Pro, Web AdSense, and Live Stream/YouTube monetization).
6. **Unified Data & Effortless Maintenance:** Central telemetry via `/studio-hub/` and `tools/eb_studio.py` (`eb status`, `eb audit`, `eb snapshot`, `eb backup`).

# AI Engineering Hygiene Guardrails (Mandatory)

1. **Event-Driven Over Polling:** Never introduce unbounded `while(true)` or tight HTTP/UI polling loops in mobile apps or background workers. Use StateFlow/signals/push/CompletableDeferred/throttled lifecycle hooks so idle battery & CPU overhead stays near zero.
2. **Clean Replacement Over Fallback Bloat:** When refactoring or fixing internal app/code features, replace the broken implementation cleanly instead of stacking `v2` wrappers, dead fallbacks, or debug shortcuts on top of broken code. *(Exception: strictly preserve user-facing save-data/schema migrations so live players never lose progression or purchases.)*
3. **Atomic Versioning & Clean Repos:** Always bump versions through centralized tooling (`tools/godot_cli.py`, `tools/eb_studio.py`, `version_manifest.json`) and never commit secrets, tokens, or multi-hundred-MB build binaries.

# Android Mobile UI & UX Standards

This workspace enforces modern, high-standard Android UI/UX guidelines:

1. **Touch Ergonomics & Targets:**
   - Interactive elements must maintain at least 48x48 dp touch target dimensions.
   - Buttons must provide tactile visual depth (3D style with pressed state).

2. **Edge-to-Edge & Banner Safe Areas:**
   - Always reserve 120-130 px top margin for adaptive AdMob banners.
   - Always reserve 80-90 px bottom margin for bottom navigation bars.

3. **Touch-Friendly Scroll Containers:**
   - Always set `horizontal_scroll_mode` and `vertical_scroll_mode` to `SCROLL_MODE_SHOW_NEVER` for mobile lists to avoid intrusive desktop scrollbars.

4. **Dynamic Theme Harmonization:**
   - Derive panel and card backgrounds dynamically from `active_theme.bg_bottom.darkened(...)` and borders from `active_theme.accent`.
   - Never hardcode raw black or opaque dark backgrounds.

5. **Internationalization (i18n):**
   - Provide generous width (180-210 px) for buttons to prevent text truncation across TR, ENG, ESP, POR.
   - Enable `autowrap_mode` on multi-line text descriptions.

# Multi-Agent Council & Ecosystem Governance

This workspace is part of the **EB Stüdyo Multi-App Ecosystem**:
1. `futbol` (`c:\Users\egebatir\Documents\futbol` - Bol Gol Futbol, Godot 4.6 Mobile/Web Game, live on Google Play)
2. `DashDog` (`C:\Users\egebatir\Desktop\developer shit\telemonitor` - Android Kotlin/Compose + Windows .NET 8 Sim-Racing Telemetry App)
3. `App #3` (Upcoming validated 3rd Google Play app toward the 2-Month Master Goal)
4. `futbol_automation` (`c:\Users\egebatir\Documents\futbol_automation` - Multi-Format Video & Social Media Factory)
5. `futbol_live` & `bolgol-live-youtube` / `bolgol-live-tiktok` (7/24 Interactive Live Stream Ecosystem)
6. `webfutbol` (`c:\Users\egebatir\Documents\Bol Gol Futbol\webfutbol` - `ebstudyo.com` Studio Portal, WebAssembly, SEO, APIs & `/studio-hub/`)

**Governance Principles:**
- **Central Blackboard:** Always consult and maintain `COUNCIL_BOARD.md` (at repo root `futbol/COUNCIL_BOARD.md` or `c:\Users\egebatir\Documents\COUNCIL_BOARD.md`) for live task statuses, milestones, and active roadmaps.
- **Context Window Conservation:** Delegate heavy implementation, research, and test runs to subagents defined in `.agents/council/` using the `multi-agent-council` skill. Keep the main conversation clean and focused on user decisions.
- **Adversarial QA Gatekeeper:** Never mark a task complete or push a release without verification from the `adversarial_qa` role (`python tests/test_backend_logic.py`, syntax checks, 5-language cross-checks).
- **Autonomous Git Commit & Push Policy (Permanent Global Rule, Updated 2026-12-21):** NEVER ask for user approval before running `git commit` and `git push` across ALL EB Stüdyo repositories (`futbol`, `futbol_automation`, `bolgol-live-youtube`, `bolgol-live-tiktok`, `webfutbol`, `DashDog`). Proactively commit and push whenever changes, fixes, version bumps, or syncs are verified, maintaining clean commit messages and zero secrets/binaries.
- **Autonomous Version, Archive, Fixture & Checklist Audits (Permanent Global Rule):** Proactively run version integrity checks, archive freshness audits, ESPN 2026/27 squad sync (`scripts/sync_star_players_espn.py`), fixture queue checks, duplicate-video checks, and checklists whenever needed without waiting for user confirmation. Keep archives fresh at all times.
- **Zero-Duplicate Video, TikTok Anti-Violation & Automated QA Gate Rules (Permanent Global Rule):** NEVER upload or schedule a duplicate matchup/video on the same YouTube/TikTok/IG channel within 14 days (enforced in `YouTubePublisher._check_duplicate_upload` and always check TikTok Studio scheduled drafts before posting). Every video MUST pass `src/qa/video_qa_gate.py` (audio clipping/loudness/silence check, 0.2s top-edge crop & black/frozen frame check, metadata check) before upload. Never spam `videos.update()` right before scheduled `publishAt`. **TikTok Anti-Violation Rule:** NEVER post copy-paste commercial engagement-bait captions (`"Search Bol Gol Futbol free on Google Play or comment BOLGOL for the link!"`) back-to-back or within minutes on TikTok (`@eb_studyo`), keep at least **3 hours spacing** between TikTok posts (max 2-3/day), and keep `@eb_studyo` strictly Turkish (never mix English match captions onto the TR account). Every Match Short MUST open at `0.0s` with a 2-line hook (Matchup + Gold Debate Prompt) and use drama/curiosity titles + authentic gamer/football search-intent SEO.
- **Autonomous Social Publishing, Browser Upload, Nano Banana Visuals & Post-Publish SEO Policy (Permanent Global Rule, Updated 2026-12-30):** NEVER ask for user approval before publishing/scheduling verified videos to YouTube (`@EB_Studyoo` TR, `@EB_Studioo` EN, `dry_run=False`), uploading/scheduling TR-only videos to Instagram (`@eb_studyo` / Meta Business Suite) and TikTok Studio (`@eb_studyo`) via the browser subagent, generating real visual assets via `image-generator` (Nano Banana), running creative concept R&D / retention optimization, or optimizing live video titles, descriptions, and tags (`videos.update()` preserving `defaultLanguage` + `defaultAudioLanguage`). Zero-token restriction is permanently lifted.
- **Strict Channel Routing Law (Updated 2026-12-30):** Turkish videos (TR fixtures, Turkish club/domestic/National Team historic legends, TR PopVS, TR Devlogs) -> YouTube `@EB_Studyoo` TR + Instagram `@eb_studyo` + TikTok `@eb_studyo`. English videos (Global fixtures, Global historic legends, EN PopVS, EN Devlogs) -> YouTube `@EB_Studioo` EN ONLY (NEVER IG/TikTok `@eb_studyo`).
- **Compact 2x/Day Schedule:** All video factory, analytics, concept R&D, and social dispatch routines run compactly twice daily (`14:00` and `20:00` `Europe/Rome`).
- **Pre-Flight Live Verification & Post-Action Report Sync Rule (Permanent Global Rule, Added 2026-12-29):**
  - **NEVER trust cached reports blindly before a mutating action** (AAB build, Google Play upload, FTP deploy, AdMob/AdSense config change, or store listing update). Always inspect report timestamps (`output/PLAY_CONSOLE_AUDIT.md`, `output/GOOGLE_INSIGHTS_REPORT.md`, `output/AUTOPILOT_REPORT.md`). If `PLAY_CONSOLE_AUDIT.json` is older than 2 hours (`STALE`), run `python tools/eb_autopilot.py --refresh-play` (or live Play API check) BEFORE building or uploading.
  - **Programmatic Duplicate Guard:** `tools/godot_cli.py --action export-aab` and `tools/play_console_deploy.py --action upload` enforce a live Google Play `versionCode` pre-flight check and automatically abort if the target `versionCode` is already uploaded/live.
  - **Mandatory Post-Action Report Sync:** Immediately AFTER any Play Console upload/update, FTP deploy, version bump, or social dispatch, refresh `output/PLAY_CONSOLE_AUDIT.md` (when Play Console changed) and `output/AUTOPILOT_REPORT.md` + `COUNCIL_BOARD.md` so the next agent always reads 100% live state.
- **Remaining Safety Gates:** Only FTP deploys (`ebstudyo.com`) and Google Play Store production AAB releases require explicit user confirmation. AdMob is ALREADY LIVE (`ads_enabled: true` since 29 Dec 2026).

# Video Automation & YouTube Publishing Standards

1. **Resolution, Rendering & Quality:**
   - Always record in native 9:16 60 FPS (Godot MovieWriter -> 1080x1920 60 FPS output).
   - Default match pacing is native smooth **24s Short Mode** (`Global.match_duration = 0`, `fast_cut = False`) for maximum Shorts completion rate, with 36s reserved for marquee UCL/Derby fixtures.
   - Enhanced Full FFmpeg 9.1 (`libass`) render quality: CRF 18 visually lossless, video bitrate 6000k, maxrate 8500k, audio bitrate 256k, YUV420p, `-14 LUFS` / `-1.5 dBTP`, plus animated word-pop ASS subtitles (`src/editor/subtitle_engine.py`) and Nano Banana real intro/fighter visuals.

2. **Top Header & Scoreboard Safety:**
   - Scoreboard top margin must be at least 115px in automation mode.
   - Dynamic zoompan hook must be arena-centered with safe vertical anchor so top buttons (`<`, `||`) and scoreboard are never cut off.

3. **CTA Block Placement & Localization:**
   - Modern glassmorphism `ebstudyo.com` CTA badge must strictly be positioned between the scoreboard bottom (y~215) and arena circle top (y~570) at y = 265..373.
   - Dimensions: Compact width (`badge_w = 660px`) and increased vertical size (`badge_h = 108px`, logo 70px, large fonts 38px/23px) for maximum readability.
   - **Language Localization:** On English channels (`EB Studio`), CTA badge text is strictly in English (`ebstudyo.com/indir/ | PLAY FREE`, `Google Play & Web • Link in Bio`). On Turkish channel (`EB Stüdyo`), it remains in Turkish (`ebstudyo.com/indir/ | ÜCRETSİZ OYNA`, `Google Play & Web • Link Kanalda`).

4. **Dynamic Stoppage / Extra Time:**
   - Never hardcode added time (+1', +2', etc.). Keep extra time dynamic to reflect natural match simulation events and late drama.
   - Post-match screen must display for 2.2s before finishing.

5. **Post-Match Title Archetypes, Nicknames & Conversion Funnel:**
   - Simulate and record the match first to extract true final score (`home_score - away_score`), scorers list, comeback status, and match events.
   - **Dynamic 5-Category Title Archetypes:** Titles must strictly avoid repetitive formulaic prefixes and reflect specific match events:
     1. **Goalscorer / Star Magic:** (e.g., `MESSI MAGIC IN MIAMI!`, `OSIMHEN ŞOV YAPTI!`, `HAALAND RUNS RIOT!`, `KANE SHOWTIME!`). Always prioritize world stars or decisive goalscorers.
     2. **European Representative (*Temsilcimiz* in TR):** When a Turkish team (Galatasaray, Fenerbahçe, Beşiktaş, Trabzonspor, Başakşehir, etc.) plays a foreign team in UEFA Champions League, Europa League, or Conference League:
        - Win: `TEMSİLCİMİZ CİMBOM'DAN DEV ZAFER!`, `TEMSİLCİMİZ FENERBAHÇE DEVİ DEVİRDİ!`
        - Stage/Clash: `TEMSİLCİMİZ KARA KARTAL AVRUPA'DA SAHNEDE!`
     3. **Match Narrative & Drama:**
        - Comeback: `EFSANE GERİ DÖNÜŞ! {WINNER_NICK} PES ETMEDİ!` / `INCREDIBLE COMEBACK! {WINNER} REFUSES TO LOSE!`
        - High-Scoring (5+ goals): `{GOALS} GOLLÜ ÇILGIN DÜELLO!` / `{GOALS}-GOAL THRILLER!`
        - Blowout (3+ goal margin): `{WINNER}'DAN GÖVDE GÖSTERİSİ!` / `{WINNER} ANNIHILATION!`
        - Defensive / Goalless (0-0 or 1-0): `KALE GOLE KAPANDI!` / `DEFENSIVE MASTERCLASS! GOALLESS STALEMATE!`
     4. **Team Nicknames & Heritage Clash:** Naturally incorporate established nicknames:
        - GS: *Cimbom* / *Aslan*, FB: *Sarı Kanarya* / *Fener*, BJK: *Kara Kartal*, TS: *Fırtına*, Başakşehir: *Boz Baykuşlar*, Samsunspor: *Kırmızı Şimşekler*, Konyaspor: *Anadolu Kartalı*.
        - Arsenal: *The Gunners*, Liverpool: *The Reds*, Real Madrid: *Los Blancos*, Barcelona: *Blaugrana*, Man City: *Cityzens*, Man United: *Red Devils*, Chelsea: *The Blues*, Bayern: *Die Roten* / *Bavarian Giants*, Dortmund: *Die Schwarzgelben*, PSG: *Les Parisiens*, Juventus: *Bianconeri*, Inter: *Nerazzurri*, Milan: *Rossoneri*, Atletico: *Colchoneros*.
        - National: *Bizim Çocuklar* (TR), *Die Mannschaft* (GER), *The Oranje* (NED), *Les Bleus* (FRA), *La Roja* (ESP), *Seleção* (POR/BRA), *The Three Lions* (ENG), *Albiceleste* (ARG), *Danish Dynamite* (DEN), *The Eagles* (SRB), *The Dragons* (WAL).
     5. **Stadium / Derby Intensity:** High-tension atmospheric hooks (`RAMS PARK'TA BÜYÜK DEPREM!`, `KADIKÖY'DE NEFESLER TUTULDU!`, `SHOCKWAVE AT THE BERNABÉU!`).
   - Title Suffix Format: `[DYNAMIC HOOK]! | [Team A] [Score or vs] [Team B] | [Tournament] | BolGol`
   - **Title Length Budgeting (Strictly <= 92 Chars):** Titles must never be truncated on mobile devices or lose the `| BolGol` brand suffix. Clean tournament names (`Champions League` / `UCL` instead of `UEFA Champions League - League Phase - MD2`) and clean internal team strings (`Roma` instead of `ROMA SC`).
   - **Evergreen Search Descriptions & Antislop Compliance:** Descriptions must drive search traffic long after the initial viral window. In addition to the conversion funnel (`https://ebstudyo.com/indir/?src=yt`), include official game metadata (`Bol Gol Futbol`, Godot Engine, Android / Web), 2D elastic physics simulation explanations, featured player lineups, and community discussion prompts. Strictly adhere to antislop R-02 (zero em dashes `-`, zero synthetic buzzwords).
   - **Conversion Funnel in Descriptions (Lead with `ebstudyo.com/indir/`):** The primary goal is pulling viewers to Bol Gol Futbol downloads (smart redirect bridge: Android 1.0-1.2s Play Store + `referrer` UTM, iOS web preview). Always use source-tagged trailing-slash URLs (`?src=yt`, `?src=ig`, `?src=tt`, `&utm_medium=live` for live streams; visual HUD badges show `ebstudyo.com/indir/`):
     - TR: `⚽ OYUNU HEMEN ÜCRETSİZ OYNAYIN: https://ebstudyo.com/indir/?src=yt\n📲 Google Play Store'da Yayında!\n🔥 Bağımsız Türk futbol simülasyonumuzu web sitemizden veya Android cihazınızdan hemen ücretsiz indirin.`
     - EN: `⚽ PLAY THE FREE GAME NOW: https://ebstudyo.com/indir/?src=yt\n📲 Live on Google Play Store!\n🔥 Experience authentic physics-driven football simulation built from scratch on Android and Web.`
     - ESP: `⚽ JUEGA GRATIS EN NUESTRA WEB: https://ebstudyo.com/indir/?src=yt\n📲 ¡Disponible gratis en Google Play Store!\n🔥 Prueba nuestro simulador de fútbol independiente gratis desde el navegador o en tu móvil Android.`
   - **Empirical Pillar-Aware Tag & Hashtag Strategy (Updated 2026-12-23 from 203 Live Channel Shorts - `src/qa/seo_control_loop.py`):**
     - **Mandatory App Name:** `Bol Gol Futbol` MUST appear in title, description, tags (#1 position), AND spoken audio/on-screen HUD copy.
     - **Match / Historic / Special Clash Pillars (`fixture`, `pillar_a_historic`, `pillar_b_popvs`):** Use **7-16 focused high-intent search tags** (`Bol Gol Futbol`, `BolGol`, both teams/characters, tournament, `maç özeti`/`match highlights`, `futbol simülasyonu`/`football simulation`, star players; YouTube API total strictly `<= 494` chars) + **4-8 focused topic hashtags**. Never stuff 30-40 generic/spam tags.
     - **Devlog Pillar (`devlog`):** Use **6-10 laser-focused tags** + **3-5 focused hashtags** ONLY (never mix broad/conflicting niches), strict **`<= 24s`** duration cap (ideal **16-20s**), **zero static spreadsheet slides** (100% moving in-game action with 1.5s floating stat badges), and **linear 60 FPS top progress bar**.
   - **6 Empirical Channel Laws (203-Video Live Audit: 116 TR + 87 EN, 2026-12-23):**
     1. **Duration Law (`<= 22s` Wins):** `<= 22s` averages `+55%` more views on TR (`3,582` vs `2,314`) and `+46%` more on EN (`1,340` vs `920`). Only marquee UCL/Derby fixtures should run 36-39s.
     2. **Drama/Shock Title Hook Law:** Never ship a flat `"Team A vs Team B"` title. For high-scoring (4+ goals) or giant-killing upset sims, dramatic shock/scoreline hooks drive 10K-26K views and 20-31 comment debates; for balanced clashes, use strong debate/curiosity hooks (`Kim Kazanır?`).
     3. **Pillar-Aware Tags & ASR/OCR Alignment:** Spoken first-3s audio (ASR) and on-screen text (OCR) carry far higher weight than backend tags; keep spoken hook, OCR text, title, and focused tags 100% aligned.
     4. **Prime Publish Windows & Spacing:** Best TR window **`15:00-17:30 UTC` (`18:00-20:30 TRT`)** (never after `23:00 TRT`!); best EN window **`15:45-20:00 UTC`**. Non-fixture uploads require **`>= 4h`** same-channel spacing; real fixtures are **exempt** and strictly follow **`kickoff - 3h UTC`**.
     5. **TR Goldmine Matchups:** Turkish Big-4 vs European giants (`Galatasaray`, `Fenerbahçe`, `Beşiktaş`, `Trabzonspor` vs `Liverpool`, `Juventus`, `Real Madrid`, `Arsenal`, `Barcelona`) generate 5x-15x views/comments - prioritize Turkish European classics in `pillar_a_historic`.
     6. **Football-First Devlog Framing:** Because the channel audience expects football action, Devlogs must open with live moving gameplay + gamer-first hooks (`"Yorumunuzu Bol Gol Futbol'a ekledim!"`), never dry accounting slides or robotic `edge-tts` when Gemini/human voice is available.
   - **National Team Name Translation:** When publishing on foreign channels (e.g. English), country/national team names MUST be translated into that language (e.g., `Germany` instead of `Almanya`, `Netherlands` instead of `Hollanda`, `Denmark` instead of `Danimarka`, `Spain` instead of `İspanya`).
   - **Match-First Hashtag Hierarchy & Localization:** 4-8 focused hashtags for match/historic/popvs (3-5 for devlog), ordered: match combination, teams, tournament, `#MaçÖzeti`/`#MatchHighlights`, `#BolGolFutbol`, `#Shorts`.

6. **Publication Scheduling (3-Hour Pre-Kickoff Rule from Oct 1, 2026):**
   - Past matches prior to Oct 1, 2026 are purged from upcoming queues.
   - Every match video from **1 October 2026** onwards must be scheduled strictly on its **ACTUAL MATCH DAY, exactly 3 hours prior to kickoff** (`publishAt = match_kickoff - 3 hours UTC`) to capture the organic search surge leading into the real match.

7. **YouTube Category Playlists & Game Title:**
   - Videos must be published with the Game title set to `Bol Gol Futbol`.
   - Every upload is automatically assigned to its matching official tournament category playlist (`National Teams`, `Champions League`, `Premier League`, `Süper Lig`, etc.), creating the playlist on demand if it does not yet exist.

8. **Fixture Scope & European Coverage:**
   - Fixture queues must maintain all Turkish Big 4 European clashes (UEFA Europa League & Champions League), UEFA Champions League marquee matches, 46 National Team games (Türkiye, Portekiz, Arjantin, İtalya, İngiltere, ABD, Fransa, İspanya, Almanya, Brezilya vb. - UEFA Nations League & FIFA World Cup Qualifiers), Marquee European Showcase games (e.g. Barcelona vs Galatasaray, Real Madrid vs Fenerbahçe), and weekly Süper Lig wildcards.

# Multi-Platform Distribution, ASO & Web Authority Standards

1. **Social Media Growth (YouTube Shorts, TikTok, Instagram Reels):**
   - Apply `content-marketer` patterns: first 1.2s hook must create cognitive dissonance or high-tension anticipation with dynamic punch-in zoom.
   - Maintain platform-specific narrative rhythm: YouTube Shorts (tactical suspense & score curiosity), TikTok (fast cuts, audio trends, high-energy goal replay), Instagram Reels (clean aesthetic showcase & stadium vibe).
   - End cards must drive traffic directly to `ebstudyo.com/indir/` (social bios use `https://ebstudyo.com/indir/?src=ig`, `?src=tt`, `?src=yt`) with clear, low-friction CTA.

2. **ASO & Store Discovery (Google Play Store):**
   - Enforce `seo-keyword-strategist` and `seo-meta-optimizer` guidelines for 5 languages (TR, ENG, ESP, POR, ITA).
   - Keep short description within 80 characters, packed with high-intent keywords (arcade football, soccer simulation, offline match).
   - Long descriptions must structure features with scannable headers, bullet points, and Google Play search semantic density.
   - Validate Data Safety, target SDK compliance, and permission minimization via `mobile-security-coder`.

3. **Web Authority, UI/UX & Conversion (`ebstudyo.com`):**
   - Apply `ui-ux-designer` and `ui-visual-validator`: maintain modern glassmorphism design tokens, accessible color contrasts (WCAG AA/AAA), and frictionless 1-click test enrollment.
   - Apply `seo-structure-architect` & `seo-authority-builder`: keep JSON-LD structured data (`Organization`, `MobileApplication`, `FAQPage`) synchronized with live app capabilities (232 teams, 46 national teams, 7 world leagues).
   - Ensure Core Web Vitals (CWV) resilience: zero audio playback before user interaction, on-demand engine loading, and responsive mobile-first layouts.

4. **Pipeline Orchestration & Resilience (`futbol_automation`):**
   - Apply `workflow-orchestration-patterns` and `async-python-patterns`: isolate render, post-production (FFmpeg 9.1), and upload jobs with graceful error recovery and automated retry with backoff.
   - Track production metrics via `src/analytics/youtube_analytics.py` and `src/archive/master_archive.py` to observe schedule adherence (`kickoff - 3 hours UTC`), retention (`averageViewPercentage`, `viewed_vs_swiped_pct`), and YouTube API quota efficiency.

<!-- antislop:start -->
## antislop & Non-Sloppy Web Architecture (Frontend & Backend)

For UI, copy, accessibility/contrast, mobile layouts, backend APIs, and code comments, follow `antislop.md` and the modular antislop skills:
- **UI / Visual:** `.agents/skills/antislop-ui/SKILL.md` (Restrained palettes, genuine hierarchy, anti-generic AI card layouts, no mindless glow/glassmorphism/gradients).
- **Copy & Text:** `.agents/skills/antislop-copywriting/SKILL.md` (Honest product-specific copy, zero buzzwords/empty claims, zero conversational AI filler).
- **Human & Accessibility:** `.agents/skills/antislop-human/SKILL.md` (WCAG AA 4.5:1 text / 3:1 non-text contrast, keyboard navigable, visible focus outlines, no mouse-only traps).
- **Mobile / Responsive Layout:** `.agents/skills/antislop-layoutmobile/SKILL.md` (Fluid typography, tap target safety 48x48+, no horizontal scroll leaks, authentic content breakpoints).
- **Code & Backend Cleanliness:** `.agents/skills/antislop-code/SKILL.md` (Zero AI banner comments/workflow narration/restating the obvious, clean idiomatic backend endpoints, robust input validation, meaningful error handling).

### Core Non-Slop Web Tenets (Frontend & Backend):
1. **Frontend Craft:** Every visual element must pass the **purpose test** (what functional or hierarchy goal does it serve?). Avoid generic AI tropes: purple-blue gradients, bento grids with uniform content, fake trust badges, and floating cards.
2. **Backend Integrity:** Avoid generic boilerplate code, dummy try-catch blocks that swallow errors, and vacuous comments (`// Handle post request`). Implement explicit status codes, strict sanitization/validation, clear schema responses, and concise architectural docstrings.
<!-- antislop:end -->

# Persistent Project Memory: Active Automations, Creative Rules & Remaining Tasks

1. **Spoiler-Free Natural Match Openings (Strict Rule):**
   - NEVER use a `0.5s` goal flash-forward spoiler cold open before match videos.
   - Always trim dead Godot intro frames (`intro_trim_sec: 1.25`) and use natural team-interaction openings configured in `futbol_automation/config/video_concepts.json`: `instant_kickoff_whistle` (referee whistle + crowd swell), `clash_zoom_shake` (arena zoom/micro-shake + `sub_thump.wav`), or `rivalry_stinger` (0.55s VS face-off badge + `swoosh.wav`).
   - Keep CTA cards crisp broadcast style (no heavy Gaussian neon blur) and show the Google Play search-bar visual cue (`create_search_cta_overlay`) in the final 2.5s.

2. **Installed Content & Growth Automations (`futbol_automation`):**
   - **Dynamic Montage & Micro-SFX (`src/editor/dynamic_montage.py`):** Rapid `0.55-0.85s` multi-match cuts (`setsar=1`), real `ebstudyo.com` headless Edge captures, real `main_menu.mp3` audio beds, and `assets/audio/sfx_pack/` (`kickoff_whistle.wav`, `crowd_swell.wav`, `sub_thump.wav`, `camera_snap.wav`, `riser_soft.wav`).
   - **Community Dev Series ("Yorumlarınızla Geliştiriyorum"):** `scripts/build_community_dev_video.py` + `config/community_dev_series.json` (Days 1-7 ready). Supports `--voice-wav` human voiceover or `edge-tts`, 10-clip rapid montage, live `ebstudyo.com` proof, and comment CTA.
   - **Conversion Funnel & Dispatch (`metadata_generator.py`, `youtube_publisher.py`, `social_manager.py`):** UTM-tagged `ebstudyo.com` and Google Play `referrer` links, automatic first conversion comment on YouTube (`_post_first_comment`), max 5 niche hashtags on IG/TikTok, `"LINK"` keyword CTA, and daily `output/ready_to_post/YYYY-MM-DD/{instagram,tiktok}/` bundles + `DISPATCH_CHECKLIST.md`.
   - **7/24 Live Stream Standard (`bolgol-live-youtube`, `bolgol-live-tiktok`, `futbol_live`):** Plain-text team chat parsing (`gs fb`, zero `!1`/`!2` voting, zero `!mac` requirement), `2.2M+ İZLENME / VIEWS` social proof ticker, queue wait-time reply, synced across all 3 live repos.

3. **Continuous Cross-Ecosystem Experimentation Engine:**
   - Governed by `futbol_automation/config/experiment_matrix.json` (v2.0, 7-day evolution cadence) and `scripts/analyze_video_experiments.py`.
   - Tracks Video (`opening_style`, `editing_pace`, `caption_typography`, `sfx_density`, `cta_format`, `hashtag_strategy`, `concept_id`, `thumbnail_style`, `duration_bucket`, `hook_palette`, `publish_offset_h`), Web (`web_conversion_variant`), Live (`live_hud_variant`), and Game UI (`game_ui_variant`).
   - Promotes winners (`>= +15%` over baseline with `>= 5` samples) and queues under-sampled arms automatically.

4. **Unified Daily Autopilot & Master Video Archive:**
   - `futbol/tools/eb_autopilot.py` (invoked via `python tools/eb_studio.py autopilot` and automatically at the end of `futbol_automation/scripts/daily_routine.py`) updates `output/AUTOPILOT_REPORT.md`, `output/AUTOPILOT_REPORT.json`, and `COUNCIL_BOARD.md`.
   - `futbol_automation/src/archive/master_archive.py` maintains `config/master_video_archive.json` and `output/MASTER_ARCHIVE_REPORT.md` across all platforms with automated integrity checks.

5. **Active Remaining Tasks & Pending User Approvals (Check `output/AUTOPILOT_REPORT.md` for live state):**
   - Run one-time interactive `python scripts/auth_youtube_analytics.py --lang both` when ready to enable live YouTube Analytics API v2 scope on TR/EN tokens.
   - Continue generating Nano Banana real visuals via `image-generator` for remaining PopVS fighters and Historic Legend scenes.
   - Pending user sign-off: `ebstudyo.com` FTP deploy, Google Play production AAB releases, DashDog Google Play full launch, and App #3 MVP selection. (AdMob is ALREADY LIVE since Dec 29, 2026.)

6. **Custom VS / Konsept Video Top Görselleri Kuralı (Strict Permanent Rule, Added 2026-12-28):**
   - Konsept / Pillar B (`custom_vs`, `popvs`) videolarında topların üstüne **ASLA** `BKLV`, `KNF`, `MC`, `RBX`, `GTA6`, `iOS`, `AND` gibi kısaltma/harf yazıları (`make_emblem` metin etiketleri) koyma.
   - Her konsept topu için mutlaka o kavramı doğrudan temsil eden **gerçek, yüksek kaliteli görsel / illüstrasyon** (`image-generator` / Nano Banana ile üretilip `process_raw_to_circle()` ile 800x800 dairesel RGBA'ya çevrilmiş `*_raw.png` -> `assets/custom_fighters/*.png`) kullan. Metin tabanlı geçici amblemle video render etme ve yayınlama.

7. **vidIQ Content Retention Audit Notes (2026-12-28, Reference: `Argentina vs France 2022 Final Rematch`, Content Score 78 / Title 81):**
   - **0:00-0:05 High-Energy Hook & Immediate Stakes:** Pure top-down static simulation starts lose casual viewers expecting immediate drama. Open with a 1.5-2.0s high-energy stakes/atmosphere flash before or transitioning into kickoff (copyright-safe stadium/crowd atmosphere B-roll, animated matchday headline/real-score context card, or punchy visual stakes stinger; avoid copyrighted FIFA/UEFA broadcast clips that trigger Content ID).
   - **0:11-0:29 Mid-Video Re-Hooks & Pacing:** Never leave long dead stretches between goals without visual or pacing variance. During quiet mid-match segments, inject dynamic on-screen tension/commentary pop-ups (e.g., `"0-0... WHO BREAKS FIRST?"`, `"WAIT FOR THE 75' DRAMA"`, `"WATCH THIS COUNTER!"`) and subtle speed ramps (e.g., 1.25x-1.45x across dead ball/no-goal gaps) to keep anticipation high.
   - **0:15-0:30 Dynamic Camera / Visual Variation (Fix Static `zoompan`):** Current `video_editor.py` only applies `zoompan` at `0-1.25s` and `5.5-6.8s`, leaving the rest of the match completely static. Add event-triggered quick punch-in zooms (`1.06x-1.12x`) and micro camera shakes synchronized to `goal_events` (goals, post hits / near-misses, final whistle) so pattern fatigue never sets in.
   - **No Early Score Spoilers on Preview/Overlay:** Keep real-vs-sim verdict overlays strictly at the final post-match reveal (never visible early or leaking the final score on the default cover frame).

8. **Visual-First YouTube Community Post & Image Poll Rule (Strict Permanent Rule, Added 2026-12-29):**
   - **Never post boring text-only walls** on YouTube Community (`@EB_Studyoo` TR & `@EB_Studioo` EN). Every Community Post MUST be **visual-first and interaction-heavy** (primarily 4-option **Image Polls / Resimli Anket** with custom 800x800 split-diagonal VS cards, or bold square visual matchup cards + 1-line debate/vote CTA).
   - **Automated Visual Bundle Generation:** `src/editor/community_visual_builder.py` (hooked into `scripts/community_post_manager.py` and `scripts/daily_routine.py`) automatically generates fresh daily TR + EN 800x800 Image Poll cards into `output/community_visuals/YYYY-MM-DD/{tr,en}/` with `visual_poll_manifest.json`.
   - **Autonomous Publishing:** Publish Visual Community Posts (Image Polls) directly to `@EB_Studyoo` (TR) and `@EB_Studioo` (EN) via YouTube Studio / Channel Posts without waiting for user approval, always keeping copy short, energetic, curiosity-driven, and including `https://ebstudyo.com`.







