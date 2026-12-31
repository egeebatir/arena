"""
Google Play Console & Play Games Services Automation
Uploads AAB builds to Play Console tracks and syncs Play Games achievements.
"""
import os
import re
import sys
import time
import json
import socket
import argparse
import subprocess

PROJECT_DIR = r"c:\Users\egebatir\Documents\futbol"
PACKAGE_NAME = "com.ebstudyo.bolgol"
SERVICE_ACCOUNT_KEY_DEFAULT = os.path.join(PROJECT_DIR, "tools", "service_account.json")
EXPORT_PRESETS_PATH = os.path.join(PROJECT_DIR, "export_presets.cfg")


def get_android_version_from_export_presets(presets_path=None):
    """Read Android version_code and version_name from Godot export_presets.cfg."""
    path = presets_path or EXPORT_PRESETS_PATH
    fallback_code, fallback_name = 47, "1.2.6"
    if not os.path.exists(path):
        return fallback_code, fallback_name
    try:
        with open(path, "r", encoding="utf-8") as f:
            content = f.read()
        android_match = re.search(
            r'\[preset\.(\d+)\]\s+.*?platform="Android"',
            content,
            flags=re.DOTALL,
        )
        if not android_match:
            return fallback_code, fallback_name
        preset_idx = android_match.group(1)
        options_match = re.search(
            rf'\[preset\.{preset_idx}\.options\](.*?)(?:\n\[preset\.|\Z)',
            content,
            flags=re.DOTALL,
        )
        if not options_match:
            return fallback_code, fallback_name
        block = options_match.group(1)
        code_m = re.search(r'^version/code=(\d+)\s*$', block, flags=re.MULTILINE)
        name_m = re.search(r'^version/name="([^"]+)"\s*$', block, flags=re.MULTILINE)
        v_code = int(code_m.group(1)) if code_m else fallback_code
        v_name = name_m.group(1).strip() if name_m else fallback_name
        return v_code, v_name
    except Exception:
        return fallback_code, fallback_name


def _detect_image_mime(path: str) -> str:
    ext = os.path.splitext(path)[1].lower()
    if ext in (".jpg", ".jpeg"):
        return "image/jpeg"
    if ext == ".png":
        return "image/png"
    if ext == ".webp":
        return "image/webp"
    raise ValueError(f"Unsupported image extension '{ext}' for {path}")


def _execute_with_retry(request_fn, label: str, max_attempts: int = 3):
    """Retry transient Play Console API network/5xx errors with exponential backoff."""
    for attempt in range(1, max_attempts + 1):
        try:
            return request_fn().execute()
        except Exception as e:
            status = getattr(getattr(e, "resp", None), "status", None)
            transient = status in (429, 500, 502, 503, 504) or isinstance(
                e, (TimeoutError, socket.timeout, ConnectionError, OSError)
            )
            if not transient or attempt == max_attempts:
                raise
            wait_s = 2 ** attempt
            print(f"  [Retry {attempt}/{max_attempts - 1}] {label} transient error ({e}); retrying in {wait_s}s...")
            sys.stdout.flush()
            time.sleep(wait_s)


def _commit_edit_with_fallback(service, edit_id: str) -> dict:
    """Commit a Play Console edit, falling back to changesNotSentForReview=True if review-locked."""
    try:
        return service.edits().commit(packageName=PACKAGE_NAME, editId=edit_id).execute()
    except Exception as e:
        msg = str(e).lower()
        if any(
            kw in msg
            for kw in (
                "changesnotsentforreview",
                "cannot be sent for review",
                "changes cannot be sent",
                "managed publishing",
            )
        ):
            print("[Play Console] Review/Managed Publishing lock detected; retrying commit with changesNotSentForReview=True...")
            return service.edits().commit(
                packageName=PACKAGE_NAME,
                editId=edit_id,
                changesNotSentForReview=True,
            ).execute()
        raise


def _validate_image_file(path: str, expected_size: tuple, max_bytes: int, label: str, require_rgb: bool = True) -> list:
    from PIL import Image

    errors = []
    if not os.path.isfile(path):
        return [f"[{label}] Missing file: {path}"]
    size_bytes = os.path.getsize(path)
    if size_bytes <= 0:
        return [f"[{label}] Empty file (0 bytes): {path}"]
    if size_bytes > max_bytes:
        errors.append(f"[{label}] File too large ({size_bytes:,} B > {max_bytes:,} B limit): {path}")
    try:
        with Image.open(path) as im:
            if im.size != expected_size:
                errors.append(f"[{label}] Invalid dimensions {im.size}, expected {expected_size}: {path}")
            if require_rgb and im.mode != "RGB":
                errors.append(f"[{label}] Invalid color mode '{im.mode}' (must be 24-bit RGB with zero alpha): {path}")
            if im.format not in ("PNG", "JPEG"):
                errors.append(f"[{label}] Unsupported image format '{im.format}' (must be PNG or JPEG): {path}")
    except Exception as e:
        errors.append(f"[{label}] Failed to decode image ({e}): {path}")
    return errors

def check_credentials(key_path=None):
    path = key_path or os.environ.get("GOOGLE_PLAY_KEY_FILE", SERVICE_ACCOUNT_KEY_DEFAULT)
    if not os.path.exists(path):
        print(f"[Play Console] Service Account JSON key not found at: {path}")
        print("To enable full Play Console automation:")
        print("1. Create a Service Account in Google Cloud Console with Google Play Developer API enabled.")
        print("2. Download the JSON key file and place it at: " + SERVICE_ACCOUNT_KEY_DEFAULT)
        print("   or set environment variable GOOGLE_PLAY_KEY_FILE=<path_to_key.json>")
        return None
    try:
        with open(path, "r", encoding="utf-8") as f:
            data = json.load(f)
        client_email = data.get("client_email", "")
        print(f"[Play Console] Validated Service Account key for: {client_email}")
        return path
    except Exception as e:
        print(f"[Play Console] Error reading Service Account key: {e}")
        return None

def _refresh_post_action_reports(reason: str = "play_console_action"):
    """Automatically refresh PLAY_CONSOLE_AUDIT and AUTOPILOT_REPORT after any live Play Console mutation."""
    audit_script = os.path.join(PROJECT_DIR, "tools", "play_console_audit.py")
    autopilot_script = os.path.join(PROJECT_DIR, "tools", "eb_autopilot.py")
    print(f"[Post-Action Sync] Refreshing Play Console & Autopilot reports after {reason}...")
    sys.stdout.flush()
    if os.path.isfile(audit_script):
        try:
            subprocess.run([sys.executable, audit_script], cwd=PROJECT_DIR, timeout=90, check=False)
        except Exception as e:
            print(f"[Post-Action Sync] Warning: play_console_audit.py failed: {e}")
    if os.path.isfile(autopilot_script):
        try:
            subprocess.run([sys.executable, autopilot_script, "--skip-subtasks"], cwd=PROJECT_DIR, timeout=60, check=False)
        except Exception as e:
            print(f"[Post-Action Sync] Warning: eb_autopilot.py failed: {e}")


def _extract_expected_version_code(aab_path: str):
    m = re.search(r'_v(\d+)_', os.path.basename(aab_path or ""))
    if m:
        return int(m.group(1))
    code, _ = get_android_version_from_export_presets()
    return code


def upload_aab(aab_path, tracks=["internal", "alpha"], release_name=None, release_notes=None, key_path=None):
    key = check_credentials(key_path)
    if not key:
        return False
    
    # Try importing googleapiclient
    try:
        from google.oauth2 import service_account
        from googleapiclient.discovery import build
        from googleapiclient.http import MediaFileUpload
    except ImportError:
        print("[Play Console] Installing required dependencies: google-api-python-client google-auth...")
        subprocess.run([sys.executable, "-m", "pip", "install", "--quiet", "google-api-python-client", "google-auth"])
        from google.oauth2 import service_account
        from googleapiclient.discovery import build
        from googleapiclient.http import MediaFileUpload

    if isinstance(tracks, str):
        tracks = [t.strip() for t in tracks.split(",") if t.strip()]

    import socket
    socket.setdefaulttimeout(300)

    print(f"[Play Console] Starting deployment of '{aab_path}' to tracks: {tracks} for package: {PACKAGE_NAME}...")
    credentials = service_account.Credentials.from_service_account_file(
        key,
        scopes=["https://www.googleapis.com/auth/androidpublisher"]
    )
    service = build("androidpublisher", "v3", credentials=credentials)

    # 1. Create edit transaction
    edit_req = service.edits().insert(packageName=PACKAGE_NAME, body={})
    edit = edit_req.execute()
    edit_id = edit["id"]
    print(f"[Play Console] Created edit transaction: {edit_id}")

    try:
        # 1.5 Pre-flight live versionCode guard: NEVER upload a duplicate or older versionCode
        expected_code = _extract_expected_version_code(aab_path)
        live_bundles = service.edits().bundles().list(packageName=PACKAGE_NAME, editId=edit_id).execute()
        existing_codes = sorted({int(b.get("versionCode", 0)) for b in live_bundles.get("bundles", []) if b.get("versionCode")})
        max_live_code = max(existing_codes) if existing_codes else 0
        if expected_code and (expected_code in existing_codes or expected_code <= max_live_code):
            live_tracks = service.edits().tracks().list(packageName=PACKAGE_NAME, editId=edit_id).execute()
            track_summary = [
                f"{t.get('track')}={[(r.get('name'), r.get('status')) for r in t.get('releases', [])]}"
                for t in live_tracks.get("tracks", [])
                if t.get("releases")
            ]
            print(f"[Pre-Flight Guard] ABORTED: versionCode {expected_code} is already uploaded/live on Play Console (max live={max_live_code}).")
            print(f"[Pre-Flight Guard] Live tracks: {' | '.join(track_summary)}")
            try:
                service.edits().delete(packageName=PACKAGE_NAME, editId=edit_id).execute()
            except Exception:
                pass
            _refresh_post_action_reports("preflight_duplicate_block")
            return False

        # 2. Upload bundle
        chunk_size = 10 * 1024 * 1024  # 10MB chunks
        media = MediaFileUpload(aab_path, mimetype="application/octet-stream", chunksize=chunk_size, resumable=True)
        request = service.edits().bundles().upload(
            packageName=PACKAGE_NAME,
            editId=edit_id,
            media_body=media
        )
        print(f"[Play Console] Uploading bundle ({os.path.getsize(aab_path):,} bytes)...")
        sys.stdout.flush()
        
        response = None
        while response is None:
            status, response = request.next_chunk()
            if status:
                print(f"[Play Console] Upload progress: {int(status.progress() * 100)}%")
                sys.stdout.flush()

        bundle_upload = response
        version_code = bundle_upload["versionCode"]
        sha256 = bundle_upload.get("sha256", "N/A")
        print(f"[Play Console] Uploaded bundle successfully!")
        print(f"  - Version Code: {version_code}")
        print(f"  - SHA256: {sha256}")
        sys.stdout.flush()

        # Default release notes if none provided (strictly <= 500 chars per language for Play Console API)
        if not release_notes:
            release_notes = [
                {
                    "language": "tr-TR",
                    "text": "• 9 Dil Desteği: Rusça, Özbekçe, Almanca ve Fransızca eklendi; tüm ülkelerde cihaz diline göre otomatik açılış.\n• Maç Günü Bildirimleri: Favori takım maçlarından 2 saat önce yerel hatırlatma (Ayarlar'dan yönetilebilir).\n• 3x Maç Sonu Ödülü & 2x Günlük Giriş: İzle-kazan ödülleri ve toplam jeton gösterimi yenilendi.\n• Çevrimdışı Ayrıcalık & Kararlılık: Elit Kulüp ve Reklamsız Oyun'da sınırsız çevrimdışı oynama, ana ekran banner düzeni ve hızlı internet toparlanması."
                },
                {
                    "language": "en-US",
                    "text": "• 9 Languages Supported: Added Russian, Uzbek, German and French with automatic locale detection worldwide.\n• Matchday Alerts: Local notifications 2h before your favorite team's kickoff (toggle anytime in Settings).\n• 3x Post-Match & 2x Daily Login Rewards: Upgraded rewarded video multipliers with clear total payouts.\n• Offline Perk & Polish: Play Offline included in Elite Club & Ad-Free Game, improved menu banner layout, seamless reconnect, and privacy-first analytics toggle."
                },
                {
                    "language": "es-ES",
                    "text": "• 9 Idiomas: Añadimos ruso, uzbeko, alemán y francés con detección automática por país.\n• Alertas de Partido: Notificaciones locales 2h antes del partido de tu equipo favorito.\n• Recompensas 3x al final del partido y 2x en inicio diario.\n• Juego sin conexión incluido en Club Élite y Juego Sin Anuncios, mejor diseño de banner y mejoras de estabilidad."
                },
                {
                    "language": "pt-BR",
                    "text": "• 9 Idiomas: Adicionados russo, uzbeque, alemão e francês com detecção automática por país.\n• Alertas de Jogo: Notificações locais 2h antes das partidas do seu time favorito.\n• Recompensas 3x pós-jogo e 2x no login diário.\n• Jogue offline incluído no Clube Elite e Jogo Sem Anúncios, layout de banner aprimorado e estabilidade geral."
                },
                {
                    "language": "it-IT",
                    "text": "• 9 Lingue Supportate: Aggiunti russo, uzbeko, tedesco e francese con rilevamento automatico della lingua.\n• Avvisi Partite: Notifiche locali 2 ore prima della partita della tua squadra preferita.\n• Premi 3x a fine partita e 2x accesso giornaliero.\n• Gioco offline incluso in Club Élite e Gioco Senza Pubblicità, banner migliorato e maggiore stabilità."
                },
                {
                    "language": "ru-RU",
                    "text": "• 9 языков: добавлены русский (с полной поддержкой кириллицы), узбекский, немецкий и французский с автоопределением.\n• Уведомления о матчах: локальные напоминания за 2 часа до игр любимой команды.\n• Награда 3x после матча и 2x за ежедневный вход.\n• Офлайн-режим в Элит Клубе и Игре без рекламы, улучшенное расположение баннера и стабильность."
                },
                {
                    "language": "de-DE",
                    "text": "• 9 Sprachen: Russisch, Usbekisch, Deutsch und Französisch mit automatischer Spracherkennung hinzugefügt.\n• Spieltag-Hinweise: Lokale Benachrichtigungen 2 Std. vor Spielen deines Lieblingsteams.\n• 3x Nachspiel-Belohnung & 2x täglicher Login-Bonus.\n• Offline spielen im Elite Club & Werbefreien Spiel enthalten, verbessertes Banner-Layout und Stabilität."
                },
                {
                    "language": "fr-FR",
                    "text": "• 9 Langues : ajout du russe, ouzbek, allemand et français avec détection automatique selon le pays.\n• Alertes Matchs : notifications locales 2h avant les matchs de ton équipe favorite.\n• Récompenses 3x fin de match et 2x connexion quotidienne.\n• Jeu hors ligne inclus dans Club Élite et Jeu Sans Pub, bannière améliorée et corrections de stabilité."
                }
            ]

        _, default_ver_name = get_android_version_from_export_presets()
        rel_name = release_name or f"{version_code} ({default_ver_name})"

        # 3. Assign bundle to each requested track
        for track in tracks:
            track_body = {
                "track": track,
                "releases": [
                    {
                        "name": rel_name,
                        "versionCodes": [str(version_code)],
                        "status": "completed",
                        "releaseNotes": release_notes
                    }
                ]
            }
            service.edits().tracks().update(
                packageName=PACKAGE_NAME,
                editId=edit_id,
                track=track,
                body=track_body
            ).execute()
            print(f"[Play Console] Assigned version {version_code} ({rel_name}) to track '{track}' with localized release notes.")

        # 4. Commit edit transaction
        commit_res = _commit_edit_with_fallback(service, edit_id)
        print(f"[Play Console] Successfully committed and published to tracks: {tracks}!")
        print(f"[Play Console] Edit Commit ID: {commit_res.get('id', edit_id)}")
        _refresh_post_action_reports(f"upload_v{version_code}")
        return True

    except Exception as e:
        print(f"[Play Console Error] Deployment failed: {e}")
        try:
            service.edits().delete(packageName=PACKAGE_NAME, editId=edit_id).execute()
            print("[Play Console] Rolled back uncommitted edit transaction.")
        except Exception:
            pass
        return False

def update_graphics(icon_path=None, feature_graphic_path=None, screenshots_dir=None, tablet_screenshots_dir=None, language="tr-TR", key_path=None):
    if not any([icon_path, feature_graphic_path, screenshots_dir, tablet_screenshots_dir]):
        print("[Play Console] No graphic paths provided (--icon, --feature, --screenshots, or --tablet-screenshots). Aborting.")
        return False

    key = check_credentials(key_path)
    if not key:
        return False
    
    try:
        from google.oauth2 import service_account
        from googleapiclient.discovery import build
        from googleapiclient.http import MediaFileUpload
    except ImportError:
        print("[Play Console] Installing required dependencies: google-api-python-client google-auth...")
        subprocess.run([sys.executable, "-m", "pip", "install", "--quiet", "google-api-python-client", "google-auth"])
        from google.oauth2 import service_account
        from googleapiclient.discovery import build
        from googleapiclient.http import MediaFileUpload

    print(f"[Play Console] Updating Store Listing graphics for package: {PACKAGE_NAME} (Language: {language})...")
    credentials = service_account.Credentials.from_service_account_file(
        key,
        scopes=["https://www.googleapis.com/auth/androidpublisher"]
    )
    service = build("androidpublisher", "v3", credentials=credentials)

    # 1. Create edit
    edit_req = service.edits().insert(packageName=PACKAGE_NAME, body={})
    edit = edit_req.execute()
    edit_id = edit["id"]
    print(f"[Play Console] Created edit transaction: {edit_id}")

    try:
        # 2. Upload icon if specified
        if icon_path and os.path.exists(icon_path):
            print(f"[Play Console] Uploading icon from {icon_path}...")
            try:
                service.edits().images().deleteall(
                    packageName=PACKAGE_NAME, editId=edit_id, language=language, imageType="icon"
                ).execute()
            except Exception:
                pass
            media = MediaFileUpload(icon_path, mimetype=_detect_image_mime(icon_path))
            service.edits().images().upload(
                packageName=PACKAGE_NAME, editId=edit_id, language=language, imageType="icon", media_body=media
            ).execute()
            print("[Play Console] Icon uploaded successfully.")

        # 3. Upload feature graphic if specified
        if feature_graphic_path and os.path.exists(feature_graphic_path):
            print(f"[Play Console] Uploading feature graphic from {feature_graphic_path}...")
            try:
                service.edits().images().deleteall(
                    packageName=PACKAGE_NAME, editId=edit_id, language=language, imageType="featureGraphic"
                ).execute()
            except Exception:
                pass
            media = MediaFileUpload(feature_graphic_path, mimetype=_detect_image_mime(feature_graphic_path))
            service.edits().images().upload(
                packageName=PACKAGE_NAME, editId=edit_id, language=language, imageType="featureGraphic", media_body=media
            ).execute()
            print("[Play Console] Feature graphic uploaded successfully.")

        # 4. Upload phone screenshots if specified
        if screenshots_dir and os.path.isdir(screenshots_dir):
            ss_files = sorted(
                [
                    os.path.join(screenshots_dir, f)
                    for f in os.listdir(screenshots_dir)
                    if f.lower().endswith((".png", ".jpg", ".jpeg"))
                ]
            )[:8]
            if ss_files:
                print(f"[Play Console] Uploading {len(ss_files)} phoneScreenshots from {screenshots_dir}...")
                try:
                    service.edits().images().deleteall(
                        packageName=PACKAGE_NAME, editId=edit_id, language=language, imageType="phoneScreenshots"
                    ).execute()
                except Exception:
                    pass
                for ss_file in ss_files:
                    mime = "image/jpeg" if ss_file.lower().endswith((".jpg", ".jpeg")) else "image/png"
                    media = MediaFileUpload(ss_file, mimetype=mime)
                    service.edits().images().upload(
                        packageName=PACKAGE_NAME, editId=edit_id, language=language, imageType="phoneScreenshots", media_body=media
                    ).execute()
                    print(f"  - Uploaded screenshot: {os.path.basename(ss_file)}")

        # 4b. Upload 16:9 landscape screenshots to tenInchScreenshots & sevenInchScreenshots for featuring eligibility
        if tablet_screenshots_dir and os.path.isdir(tablet_screenshots_dir):
            tab_files = sorted(
                [
                    os.path.join(tablet_screenshots_dir, f)
                    for f in os.listdir(tablet_screenshots_dir)
                    if f.lower().endswith((".png", ".jpg", ".jpeg"))
                ]
            )[:8]
            if tab_files:
                for img_type in ("sevenInchScreenshots", "tenInchScreenshots"):
                    print(f"[Play Console] Uploading {len(tab_files)} {img_type} from {tablet_screenshots_dir}...")
                    try:
                        service.edits().images().deleteall(
                            packageName=PACKAGE_NAME, editId=edit_id, language=language, imageType=img_type
                        ).execute()
                    except Exception:
                        pass
                    for tf in tab_files:
                        mime = "image/jpeg" if tf.lower().endswith((".jpg", ".jpeg")) else "image/png"
                        media = MediaFileUpload(tf, mimetype=mime)
                        service.edits().images().upload(
                            packageName=PACKAGE_NAME, editId=edit_id, language=language, imageType=img_type, media_body=media
                        ).execute()
                        print(f"  - Uploaded {img_type}: {os.path.basename(tf)}")

        # 5. Commit edit
        _commit_edit_with_fallback(service, edit_id)
        print("[Play Console] Successfully committed and published graphic changes!")
        return True
    except Exception as e:
        print(f"[Play Console] Error updating graphics: {e}")
        try:
            service.edits().delete(packageName=PACKAGE_NAME, editId=edit_id).execute()
        except Exception:
            pass
        return False

def check_store_version():
    import urllib.request
    import re
    url = f"https://play.google.com/store/apps/details?id={PACKAGE_NAME}&hl=en&gl=US"
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
        with urllib.request.urlopen(req, timeout=15) as resp:
            html = resp.read().decode("utf-8", errors="ignore")
        m = re.search(r'\[\[\["(\d+\.\d+\.\d+)"\]\]', html)
        live_ver = m.group(1) if m else None
        print(f"[Play Store] Live public store version for {PACKAGE_NAME}: {live_ver or 'Not publicly listed / Closed Beta only'}")
        return live_ver
    except Exception as e:
        print(f"[Play Store] Could not query store page ({e})")
        return None

def sync_web_version(version_code: int, version_name: str, force: bool = False):
    live_ver = check_store_version()
    if not force and live_ver != version_name:
        print(f"[Sync Guard] Aborting ebstudyo.com/api/version.json update: Play Store live version is '{live_ver}', not '{version_name}'.")
        print("[Sync Guard] Re-run with --force after Play Console review completes and the update is live.")
        return False
    web_ver_path = r"C:\Users\egebatir\Documents\Bol Gol Futbol\webfutbol\api\version.json"
    payload = {
        "version_code": int(version_code),
        "version_name": str(version_name),
        "store_url": f"https://play.google.com/store/apps/details?id={PACKAGE_NAME}"
    }
    with open(web_ver_path, "w", encoding="utf-8") as f:
        json.dump(payload, f, indent=2)
    print(f"[Sync] Updated {web_ver_path} -> {version_name} ({version_code})")
    return True

def validate_aso_listings_data(data: dict) -> list:
    errors = []
    locales = data.get("locales", {})
    if not locales:
        errors.append("No 'locales' dictionary found in ASO listings JSON.")
        return errors

    if data.get("promo_video_url"):
        errors.append("Global 'promo_video_url' is forbidden; use strictly localized 'promo_video_urls' map.")
    promo_map = data.get("promo_video_urls", {}) or {}
    if "default" in promo_map:
        errors.append("'promo_video_urls.default' fallback is forbidden to prevent wrong-language videos.")

    banned_substrings = ["—", "--"]
    for lang, item in locales.items():
        title = item.get("title", "").strip()
        short_desc = item.get("shortDescription", "").strip()
        full_desc = item.get("fullDescription", "").strip()

        if not title or len(title) > 30:
            errors.append(f"[{lang}] Title length invalid ({len(title)}/30): '{title}'")
        if not short_desc or len(short_desc) > 80:
            errors.append(f"[{lang}] shortDescription length invalid ({len(short_desc)}/80): '{short_desc}'")
        if len(full_desc) < 400 or len(full_desc) > 4000:
            errors.append(f"[{lang}] fullDescription length invalid ({len(full_desc)}/4000)")

        combined = f"{title}\n{short_desc}\n{full_desc}"
        for bad in banned_substrings:
            if bad in combined:
                errors.append(f"[{lang}] Contains forbidden punctuation '{bad}'")
        if "ebstudyo.com" not in full_desc:
            errors.append(f"[{lang}] Missing ebstudyo.com web ecosystem bridge in fullDescription")

    return errors


def fetch_listings(key_path=None):
    key = check_credentials(key_path)
    if not key:
        return False
    from google.oauth2 import service_account
    from googleapiclient.discovery import build

    credentials = service_account.Credentials.from_service_account_file(
        key, scopes=["https://www.googleapis.com/auth/androidpublisher"]
    )
    service = build("androidpublisher", "v3", credentials=credentials)
    edit = service.edits().insert(packageName=PACKAGE_NAME, body={}).execute()
    edit_id = edit["id"]
    try:
        res = service.edits().listings().list(packageName=PACKAGE_NAME, editId=edit_id).execute()
        listings = res.get("listings", [])
        print(f"[Play Console] Found {len(listings)} live store listing(s):")
        for item in listings:
            lang = item.get("language")
            title = item.get("title", "")
            short_d = item.get("shortDescription", "")
            full_d = item.get("fullDescription", "")
            print(f"  - {lang}: title='{title}' ({len(title)}c), short={len(short_d)}c, full={len(full_d)}c")
        return True
    finally:
        try:
            service.edits().delete(packageName=PACKAGE_NAME, editId=edit_id).execute()
        except Exception:
            pass


def update_listings(aso_json_path=None, dry_run=False, include_video=False, only_lang=None, key_path=None):
    aso_path = aso_json_path or os.path.join(PROJECT_DIR, "store_assets", "aso_listings.json")
    if not os.path.exists(aso_path):
        print(f"[Play Console] ASO JSON file not found: {aso_path}")
        return False

    with open(aso_path, "r", encoding="utf-8") as f:
        data = json.load(f)

    errors = validate_aso_listings_data(data)
    if errors:
        print("[ASO Validation FAILED]:")
        for err in errors:
            print("  -", err)
        return False

    locales = data.get("locales", {})
    if only_lang:
        wanted = {x.strip() for x in only_lang.split(",") if x.strip()}
        locales = {k: v for k, v in locales.items() if k in wanted}
        if not locales:
            print(f"[Play Console] No matching locales found for --lang '{only_lang}'")
            return False

    promo_video_map = data.get("promo_video_urls", {}) or {}

    print(f"[ASO Validation PASS] Prepared {len(locales)} locale(s):")
    for lang, item in locales.items():
        t = item["title"].strip()
        s = item["shortDescription"].strip()
        fd = item["fullDescription"].strip()
        vid_tag = ""
        if include_video:
            rv = str(promo_video_map.get(lang, "")).strip()
            vid_tag = f" | Video={rv[-11:] if rv else 'CLEARED'}"
        print(f"  * {lang:6s} | Title ({len(t):2d}/30): {t} | Short ({len(s):2d}/80) | Full ({len(fd):4d}/4000){vid_tag}")

    if dry_run:
        print("[Dry Run] Skipping Google Play Console API write (--dry-run enabled).")
        return True

    key = check_credentials(key_path)
    if not key:
        return False

    from google.oauth2 import service_account
    from googleapiclient.discovery import build

    credentials = service_account.Credentials.from_service_account_file(
        key, scopes=["https://www.googleapis.com/auth/androidpublisher"]
    )
    service = build("androidpublisher", "v3", credentials=credentials)
    edit = service.edits().insert(packageName=PACKAGE_NAME, body={}).execute()
    edit_id = edit["id"]
    print(f"[Play Console] Created edit transaction: {edit_id}")

    try:
        for lang, item in locales.items():
            body = {
                "language": lang,
                "title": item["title"].strip(),
                "shortDescription": item["shortDescription"].strip(),
                "fullDescription": item["fullDescription"].strip(),
            }
            if include_video:
                resolved_vid = str(promo_video_map.get(lang, "")).strip()
                if resolved_vid:
                    body["video"] = resolved_vid
            service.edits().listings().update(
                packageName=PACKAGE_NAME,
                editId=edit_id,
                language=lang,
                body=body
            ).execute()
            print(f"  - Staged listing update for {lang} (video={body.get('video', 'CLEARED') if include_video else 'UNCHANGED/OMITTED'})")

        commit_res = _commit_edit_with_fallback(service, edit_id)
        print(f"[Play Console] Committed store listings for {len(locales)} locale(s)! Edit ID: {commit_res.get('id', edit_id)}")
        return True
    except Exception as e:
        print(f"[Play Console Error] Failed updating store listings: {e}")
        try:
            service.edits().delete(packageName=PACKAGE_NAME, editId=edit_id).execute()
            print("[Play Console] Rolled back uncommitted edit transaction.")
        except Exception:
            pass
        return False


def update_screenshots_batch(captioned_root=None, dry_run=False, only_lang=None, key_path=None):
    root_dir = captioned_root or os.path.join(PROJECT_DIR, "store_assets", "screenshots_captioned")
    if not os.path.isdir(root_dir):
        print(f"[Play Console] Captioned screenshots root not found: {root_dir}")
        return False

    locales = sorted([d for d in os.listdir(root_dir) if os.path.isdir(os.path.join(root_dir, d))])
    if only_lang:
        wanted = {x.strip() for x in only_lang.split(",") if x.strip()}
        locales = [l for l in locales if l in wanted]

    if not locales:
        print("[Play Console] No locale screenshot directories found.")
        return False

    for loc in locales:
        loc_dir = os.path.join(root_dir, loc)
        pngs = sorted([f for f in os.listdir(loc_dir) if f.lower().endswith(".png")])[:8]
        if len(pngs) < 2:
            print(f"[Screenshot Check FAILED] {loc} has fewer than 2 PNGs.")
            return False
        print(f"  * {loc:6s} | {len(pngs)} screenshots ready ({', '.join(pngs[:2])} ...)")

    if dry_run:
        print(f"[Dry Run] Verified {len(locales)} locale screenshot packs locally (--dry-run enabled).")
        return True

    key = check_credentials(key_path)
    if not key:
        return False

    from google.oauth2 import service_account
    from googleapiclient.discovery import build
    from googleapiclient.http import MediaFileUpload

    credentials = service_account.Credentials.from_service_account_file(
        key, scopes=["https://www.googleapis.com/auth/androidpublisher"]
    )
    service = build("androidpublisher", "v3", credentials=credentials)
    edit = service.edits().insert(packageName=PACKAGE_NAME, body={}).execute()
    edit_id = edit["id"]
    print(f"[Play Console] Created batch screenshot edit transaction: {edit_id}")

    try:
        for loc in locales:
            loc_dir = os.path.join(root_dir, loc)
            ss_files = sorted([os.path.join(loc_dir, f) for f in os.listdir(loc_dir) if f.lower().endswith(".png")])[:8]
            try:
                service.edits().images().deleteall(
                    packageName=PACKAGE_NAME, editId=edit_id, language=loc, imageType="phoneScreenshots"
                ).execute()
            except Exception:
                pass
            for ss_file in ss_files:
                media = MediaFileUpload(ss_file, mimetype="image/png")
                service.edits().images().upload(
                    packageName=PACKAGE_NAME, editId=edit_id, language=loc, imageType="phoneScreenshots", media_body=media
                ).execute()
            print(f"  - Uploaded {len(ss_files)} phoneScreenshots for {loc}")

        commit_res = _commit_edit_with_fallback(service, edit_id)
        print(f"[Play Console] Committed screenshots for {len(locales)} locale(s)! Edit ID: {commit_res.get('id', edit_id)}")
        return True
    except Exception as e:
        print(f"[Play Console Error] Batch screenshot upload failed: {e}")
        try:
            service.edits().delete(packageName=PACKAGE_NAME, editId=edit_id).execute()
        except Exception:
            pass
        return False


def deploy_storefront_atomic(
    aso_json_path=None,
    icons_root=None,
    feature_root=None,
    screenshots_root=None,
    landscape_root=None,
    dry_run=False,
    include_video=False,
    video_locales=None,
    only_lang=None,
    key_path=None,
):
    """Atomically stage and validate/commit all localized listings and graphics in one edit."""
    aso_path = aso_json_path or os.path.join(PROJECT_DIR, "store_assets", "aso_listings.json")
    icons_dir = icons_root or os.path.join(PROJECT_DIR, "store_assets", "icons_localized")
    features_dir = feature_root or os.path.join(PROJECT_DIR, "store_assets", "feature_graphics_localized")
    phone_root = screenshots_root or os.path.join(PROJECT_DIR, "store_assets", "screenshots_captioned")
    tablet_root = landscape_root or os.path.join(PROJECT_DIR, "store_assets", "screenshots_landscape")

    if not os.path.isfile(aso_path):
        print(f"[Preflight FAILED] ASO JSON file not found: {aso_path}")
        return False

    with open(aso_path, "r", encoding="utf-8") as f:
        data = json.load(f)

    errors = validate_aso_listings_data(data)
    locales = data.get("locales", {})
    if only_lang:
        wanted = {x.strip() for x in only_lang.split(",") if x.strip()}
        locales = {k: v for k, v in locales.items() if k in wanted}
        if not locales:
            errors.append(f"No matching locales found for --lang '{only_lang}'")

    promo_video_map = data.get("promo_video_urls", {}) or {}
    if video_locales:
        video_target_locales = {x.strip() for x in video_locales.split(",") if x.strip()}
    elif include_video:
        video_target_locales = {k for k in locales.keys() if str(promo_video_map.get(k, "")).strip()}
    else:
        video_target_locales = set()

    def _resolve_promo_video(loc_code: str) -> str:
        if loc_code not in video_target_locales:
            return ""
        return str(promo_video_map.get(loc_code, "")).strip()

    asset_plan = {}
    landscape_plan = {}

    for loc in locales:
        icon_file = os.path.join(icons_dir, loc, "icon_512x512.png")
        errors.extend(
            _validate_image_file(icon_file, (512, 512), 1024 * 1024, f"{loc}/icon", require_rgb=True)
        )

        feat_file = os.path.join(features_dir, loc, "feature_graphic_1024x500.png")
        if not os.path.isfile(feat_file):
            alt_jpg = os.path.join(features_dir, loc, "feature_graphic_1024x500.jpg")
            if os.path.isfile(alt_jpg):
                feat_file = alt_jpg
        errors.extend(
            _validate_image_file(feat_file, (1024, 500), 15 * 1024 * 1024, f"{loc}/featureGraphic", require_rgb=True)
        )

        loc_phone_dir = os.path.join(phone_root, loc)
        phone_files = []
        if not os.path.isdir(loc_phone_dir):
            errors.append(f"[{loc}/phoneScreenshots] Missing directory: {loc_phone_dir}")
        else:
            phone_files = sorted(
                os.path.join(loc_phone_dir, fn)
                for fn in os.listdir(loc_phone_dir)
                if fn.lower().endswith((".png", ".jpg", ".jpeg"))
            )[:8]
            if len(phone_files) < 2:
                errors.append(f"[{loc}/phoneScreenshots] Expected 2..8 images, found {len(phone_files)} in {loc_phone_dir}")
            for pf in phone_files:
                errors.extend(
                    _validate_image_file(
                        pf, (1080, 1920), 8 * 1024 * 1024, f"{loc}/phone/{os.path.basename(pf)}", require_rgb=True
                    )
                )

        asset_plan[loc] = {
            "icon": icon_file,
            "feature": feat_file,
            "phone": phone_files,
        }

    if os.path.isdir(tablet_root):
        for loc in sorted(os.listdir(tablet_root)):
            loc_tab_dir = os.path.join(tablet_root, loc)
            if not os.path.isdir(loc_tab_dir) or loc not in locales:
                continue
            tab_files = sorted(
                os.path.join(loc_tab_dir, fn)
                for fn in os.listdir(loc_tab_dir)
                if fn.lower().endswith((".png", ".jpg", ".jpeg"))
            )[:8]
            if len(tab_files) < 2:
                errors.append(f"[{loc}/landscape] Expected 2..8 images, found {len(tab_files)} in {loc_tab_dir}")
            for tf in tab_files:
                errors.extend(
                    _validate_image_file(
                        tf, (1920, 1080), 8 * 1024 * 1024, f"{loc}/landscape/{os.path.basename(tf)}", require_rgb=True
                    )
                )
            landscape_plan[loc] = tab_files

    if errors:
        print(f"[Preflight FAILED] Found {len(errors)} validation error(s); aborting BEFORE Play Console API call:")
        for err in errors:
            print("  -", err)
        return False

    total_phone = sum(len(v["phone"]) for v in asset_plan.values())
    total_landscape = sum(len(v) for v in landscape_plan.values())
    print(f"[Preflight PASS] Verified {len(locales)} locale(s) locally (100% RGB, exact dimensions, ASO limits):")
    print(f"  - Icons: {len(locales)}x 512x512 RGB PNG (<= 1 MB)")
    print(f"  - Feature Graphics: {len(locales)}x 1024x500 RGB")
    print(f"  - Phone Screenshots: {total_phone}x 1080x1920 RGB across {len(locales)} locales")
    print(f"  - Landscape 16:9 Slots (7in & 10in): {total_landscape}x 1920x1080 RGB across {list(landscape_plan.keys())}")
    print(f"  - Promo Video Attached Locales: {sorted(video_target_locales) if video_target_locales else 'NONE (omitted globally)'}")

    key = check_credentials(key_path)
    if not key:
        return False

    from google.oauth2 import service_account
    from googleapiclient.discovery import build
    from googleapiclient.http import MediaFileUpload

    socket.setdefaulttimeout(300)
    credentials = service_account.Credentials.from_service_account_file(
        key, scopes=["https://www.googleapis.com/auth/androidpublisher"]
    )
    service = build("androidpublisher", "v3", credentials=credentials)

    edit = service.edits().insert(packageName=PACKAGE_NAME, body={}).execute()
    edit_id = edit["id"]
    print(f"[Play Console] Opened single atomic edit transaction: {edit_id}")
    sys.stdout.flush()

    try:
        # Step 1: Stage ALL localized store listings FIRST (required before uploading images for new locales)
        print(f"[Step 1/6] Staging {len(locales)} localized store listings...")
        for loc, item in locales.items():
            body = {
                "language": loc,
                "title": item["title"].strip(),
                "shortDescription": item["shortDescription"].strip(),
                "fullDescription": item["fullDescription"].strip(),
            }
            resolved_vid = _resolve_promo_video(loc)
            if resolved_vid:
                body["video"] = resolved_vid
            _execute_with_retry(
                lambda l=loc, b=body: service.edits().listings().update(
                    packageName=PACKAGE_NAME, editId=edit_id, language=l, body=b
                ),
                f"listings.update({loc})",
            )
            print(f"  - Staged listing: {loc} (video={'YES:' + resolved_vid[-11:] if 'video' in body else 'OMITTED'})")
        sys.stdout.flush()

        # Step 2: Stage localized icons
        print(f"[Step 2/6] Uploading {len(locales)} localized 512x512 icons...")
        for loc in locales:
            icon_path = asset_plan[loc]["icon"]
            try:
                service.edits().images().deleteall(
                    packageName=PACKAGE_NAME, editId=edit_id, language=loc, imageType="icon"
                ).execute()
            except Exception:
                pass
            mime = _detect_image_mime(icon_path)
            _execute_with_retry(
                lambda l=loc, p=icon_path, m=mime: service.edits().images().upload(
                    packageName=PACKAGE_NAME,
                    editId=edit_id,
                    language=l,
                    imageType="icon",
                    media_body=MediaFileUpload(p, mimetype=m),
                ),
                f"icon.upload({loc})",
            )
            print(f"  - Staged icon: {loc}")
        sys.stdout.flush()

        # Step 3: Stage localized feature graphics
        print(f"[Step 3/6] Uploading {len(locales)} localized 1024x500 feature graphics...")
        for loc in locales:
            feat_path = asset_plan[loc]["feature"]
            try:
                service.edits().images().deleteall(
                    packageName=PACKAGE_NAME, editId=edit_id, language=loc, imageType="featureGraphic"
                ).execute()
            except Exception:
                pass
            mime = _detect_image_mime(feat_path)
            _execute_with_retry(
                lambda l=loc, p=feat_path, m=mime: service.edits().images().upload(
                    packageName=PACKAGE_NAME,
                    editId=edit_id,
                    language=l,
                    imageType="featureGraphic",
                    media_body=MediaFileUpload(p, mimetype=m),
                ),
                f"featureGraphic.upload({loc})",
            )
            print(f"  - Staged featureGraphic: {loc}")
        sys.stdout.flush()

        # Step 4: Stage localized phone screenshots
        print(f"[Step 4/6] Uploading {total_phone} localized phoneScreenshots across {len(locales)} locales...")
        for loc in locales:
            try:
                service.edits().images().deleteall(
                    packageName=PACKAGE_NAME, editId=edit_id, language=loc, imageType="phoneScreenshots"
                ).execute()
            except Exception:
                pass
            for pf in asset_plan[loc]["phone"]:
                mime = _detect_image_mime(pf)
                _execute_with_retry(
                    lambda l=loc, p=pf, m=mime: service.edits().images().upload(
                        packageName=PACKAGE_NAME,
                        editId=edit_id,
                        language=l,
                        imageType="phoneScreenshots",
                        media_body=MediaFileUpload(p, mimetype=m),
                    ),
                    f"phoneScreenshots.upload({loc}/{os.path.basename(pf)})",
                )
            print(f"  - Staged {len(asset_plan[loc]['phone'])} phoneScreenshots: {loc}")
        sys.stdout.flush()

        # Step 5: Stage 16:9 landscape tablet/featuring screenshots
        if landscape_plan:
            print(f"[Step 5/6] Uploading 16:9 landscape screenshots for {list(landscape_plan.keys())}...")
            for loc, tab_files in landscape_plan.items():
                for slot in ("sevenInchScreenshots", "tenInchScreenshots"):
                    try:
                        service.edits().images().deleteall(
                            packageName=PACKAGE_NAME, editId=edit_id, language=loc, imageType=slot
                        ).execute()
                    except Exception:
                        pass
                    for tf in tab_files:
                        mime = _detect_image_mime(tf)
                        _execute_with_retry(
                            lambda l=loc, s=slot, p=tf, m=mime: service.edits().images().upload(
                                packageName=PACKAGE_NAME,
                                editId=edit_id,
                                language=l,
                                imageType=s,
                                media_body=MediaFileUpload(p, mimetype=m),
                            ),
                            f"{slot}.upload({loc}/{os.path.basename(tf)})",
                        )
                print(f"  - Staged {len(tab_files)}x sevenInch & tenInchScreenshots: {loc}")
        else:
            print("[Step 5/6] No landscape screenshot directories matched target locales; skipping tablet slots.")
        sys.stdout.flush()

        # Step 6: Server-side validation before commit (or cleanup on dry-run)
        print("[Step 6/6] Running Google Play Console server-side edits().validate()...")
        val_res = service.edits().validate(packageName=PACKAGE_NAME, editId=edit_id).execute()
        print(f"[API VALIDATE PASS] Server-side edit validation succeeded (Edit ID: {val_res.get('id', edit_id)}).")

        if dry_run:
            service.edits().delete(packageName=PACKAGE_NAME, editId=edit_id).execute()
            print(f"[Dry Run] Cleanly deleted validated edit {edit_id} without committing.")
            return True

        commit_res = _commit_edit_with_fallback(service, edit_id)
        print(f"[Play Console] Atomic storefront commit SUCCEEDED! Edit ID: {commit_res.get('id', edit_id)}")
        return True

    except Exception as e:
        print(f"[Play Console Error] Atomic storefront deployment failed: {e}")
        try:
            service.edits().delete(packageName=PACKAGE_NAME, editId=edit_id).execute()
            print(f"[Play Console] Rolled back uncommitted edit transaction: {edit_id}")
        except Exception:
            pass
        return False


def sync_iap_listings(iap_json_path=None, dry_run=False, key_path=None):
    """Localize Bol Gol Futbol one-time products across all 24 Google Play locales via monetization.onetimeproducts.patch."""
    path = iap_json_path or os.path.join(PROJECT_DIR, "store_assets", "play_console_growth_pack", "iap_listings_localized.json")
    if not os.path.isfile(path):
        print(f"[IAP Sync] Missing localized IAP JSON: {path}")
        return False
    with open(path, "r", encoding="utf-8") as f:
        iap_data = json.load(f)

    for pid, listings in iap_data.items():
        for entry in listings:
            assert 2 <= len(entry["title"]) <= 55, f"IAP {pid} {entry['languageCode']} title length invalid"
            assert 5 <= len(entry["description"]) <= 200, f"IAP {pid} {entry['languageCode']} description length invalid"
        print(f"[IAP Preflight PASS] {pid}: {len(listings)} localized listings verified.")

    if dry_run:
        print("[Dry Run] Skipping monetization.onetimeproducts.patch write.")
        return True

    key = check_credentials(key_path)
    if not key:
        return False
    from google.oauth2 import service_account
    from googleapiclient.discovery import build

    credentials = service_account.Credentials.from_service_account_file(
        key, scopes=["https://www.googleapis.com/auth/androidpublisher"]
    )
    service = build("androidpublisher", "v3", credentials=credentials, cache_discovery=False)

    for pid, listings in iap_data.items():
        current = service.monetization().onetimeproducts().get(packageName=PACKAGE_NAME, productId=pid).execute()
        reg_ver = current.get("regionsVersion", {}).get("version", "2026/01")
        body = {
            "packageName": PACKAGE_NAME,
            "productId": pid,
            "listings": listings,
        }
        service.monetization().onetimeproducts().patch(
            packageName=PACKAGE_NAME,
            productId=pid,
            updateMask="listings",
            regionsVersion_version=reg_ver,
            body=body,
        ).execute()
        print(f"[Play Console] Patched IAP '{pid}' listings -> {len(listings)} locales LIVE!")
    return True


if __name__ == "__main__":
    default_v_code, default_v_name = get_android_version_from_export_presets()
    parser = argparse.ArgumentParser(description="Google Play Console Deploy Tool")
    parser.add_argument(
        "--action",
        choices=[
            "check",
            "upload",
            "update_graphics",
            "update_screenshots_batch",
            "update_listings",
            "fetch_listings",
            "check_store",
            "sync_web_version",
            "deploy_storefront_atomic",
            "sync_iap_listings",
        ],
        default="check",
    )
    parser.add_argument("--aab", type=str, help="Path to AAB file to upload")
    parser.add_argument("--track", type=str, default="internal,alpha", help="Comma-separated list of tracks (internal, alpha, beta, production)")
    parser.add_argument("--name", type=str, default=None, help="Release name e.g. '41 (1.2.0)'")
    parser.add_argument("--version-code", type=int, default=default_v_code, help="Version code for sync_web_version (defaults to export_presets.cfg)")
    parser.add_argument("--version-name", type=str, default=default_v_name, help="Version name for sync_web_version (defaults to export_presets.cfg)")
    parser.add_argument("--force", action="store_true", help="Force sync_web_version even if public Play Store listing differs (e.g. approved closed beta)")
    parser.add_argument("--icon", type=str, default=None, help="Path to 512x512 icon PNG/JPG (explicit opt-in for update_graphics)")
    parser.add_argument("--feature", type=str, default=None, help="Path to 1024x500 feature graphic PNG/JPG (explicit opt-in for update_graphics)")
    parser.add_argument("--screenshots", type=str, default=None, help="Directory of phoneScreenshots to upload")
    parser.add_argument("--tablet-screenshots", type=str, default=None, help="Directory of 16:9 landscape screenshots for 7-inch and 10-inch featuring slots")
    parser.add_argument("--icons-dir", type=str, default=None, help="Root of localized icons (<locale>/icon_512x512.png) for deploy_storefront_atomic")
    parser.add_argument("--feature-dir", type=str, default=None, help="Root of localized feature graphics (<locale>/feature_graphic_1024x500.png) for deploy_storefront_atomic")
    parser.add_argument("--landscape-screenshots", type=str, default=None, help="Root of localized 16:9 landscape screenshots (<locale>/*.png) for deploy_storefront_atomic")
    parser.add_argument("--aso-json", type=str, default=r"c:\Users\egebatir\Documents\futbol\store_assets\aso_listings.json", help="Path to ASO localized listings JSON")
    parser.add_argument("--dry-run", action="store_true", help="Validate without committing changes to Play Console")
    parser.add_argument("--include-video", action="store_true", help="Include promo_video_url across target locales (opt-in; omitted by default)")
    parser.add_argument("--video-locales", type=str, default=None, help="Comma-separated locales allowed to receive promo_video_url (e.g. tr-TR)")
    parser.add_argument("--lang", type=str, default=None, help="Locale code (e.g. tr-TR) or comma-separated locales")
    parser.add_argument("--key", type=str, help="Path to Service Account JSON key")
    args = parser.parse_args()

    if args.action == "check":
        check_credentials(args.key)
    elif args.action == "check_store":
        check_store_version()
    elif args.action == "fetch_listings":
        fetch_listings(key_path=args.key)
    elif args.action == "update_listings":
        ok = update_listings(aso_json_path=args.aso_json, dry_run=args.dry_run, include_video=args.include_video, only_lang=args.lang, key_path=args.key)
        if not ok:
            sys.exit(1)
        if not args.dry_run:
            _refresh_post_action_reports("update_listings")
    elif args.action == "update_screenshots_batch":
        ok = update_screenshots_batch(captioned_root=args.screenshots, dry_run=args.dry_run, only_lang=args.lang, key_path=args.key)
        if not ok:
            sys.exit(1)
        if not args.dry_run:
            _refresh_post_action_reports("update_screenshots_batch")
    elif args.action == "deploy_storefront_atomic":
        ok = deploy_storefront_atomic(
            aso_json_path=args.aso_json,
            icons_root=args.icons_dir,
            feature_root=args.feature_dir,
            screenshots_root=args.screenshots,
            landscape_root=args.landscape_screenshots,
            dry_run=args.dry_run,
            include_video=args.include_video,
            video_locales=args.video_locales,
            only_lang=args.lang,
            key_path=args.key,
        )
        if not ok:
            sys.exit(1)
        if not args.dry_run:
            _refresh_post_action_reports("deploy_storefront_atomic")
    elif args.action == "sync_iap_listings":
        ok = sync_iap_listings(dry_run=args.dry_run, key_path=args.key)
        if not ok:
            sys.exit(1)
        if not args.dry_run:
            _refresh_post_action_reports("sync_iap_listings")
    elif args.action == "sync_web_version":
        sync_web_version(args.version_code, args.version_name, force=args.force)
    elif args.action == "upload":
        if not args.aab or not os.path.exists(args.aab):
            print(f"Error: AAB file not found at '{args.aab}'")
            sys.exit(1)
        ok = upload_aab(args.aab, tracks=args.track, release_name=args.name, key_path=args.key)
        if not ok:
            sys.exit(1)
    elif args.action == "update_graphics":
        target_lang = args.lang or "tr-TR"
        ok = update_graphics(icon_path=args.icon, feature_graphic_path=args.feature, screenshots_dir=args.screenshots, tablet_screenshots_dir=args.tablet_screenshots, language=target_lang, key_path=args.key)
        if not ok:
            sys.exit(1)
        _refresh_post_action_reports("update_graphics")


