#!/usr/bin/env python3
"""
EB Studio Unified Multi-App Release, Propagation & Archive Engine
Pure stdlib Python 3 orchestrator driven by config/ecosystem_registry.json.
"""
import argparse
import datetime
import difflib
import hashlib
import html.parser
import io
import json
import os
import re
import shutil
import subprocess
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

TOOLS_DIR = os.path.dirname(os.path.abspath(__file__))
FUTBOL_DIR = os.path.dirname(TOOLS_DIR)
REGISTRY_PATH = os.path.join(FUTBOL_DIR, "config", "ecosystem_registry.json")

if TOOLS_DIR not in sys.path:
    sys.path.insert(0, TOOLS_DIR)

import eb_studio  # noqa: E402


def _ensure_utf8_stdout() -> None:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    elif hasattr(sys.stdout, "buffer") and getattr(sys.stdout, "encoding", "").lower() != "utf-8":
        sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding="utf-8", errors="replace")


def load_registry(path: str = REGISTRY_PATH) -> dict:
    if not os.path.isfile(path):
        raise FileNotFoundError(f"Ecosystem registry not found: {path}")
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)


def _sha256_file(path: str) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        while True:
            chunk = f.read(1024 * 1024)
            if not chunk:
                break
            h.update(chunk)
    return h.hexdigest()


def _utc_now_iso() -> str:
    return datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def _utc_mtime_iso(path: str) -> str:
    ts = os.path.getmtime(path)
    return datetime.datetime.fromtimestamp(ts, tz=datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def _today_iso() -> str:
    return datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d")


def _matches_archive_target(filename: str, target: dict) -> bool:
    lower = filename.lower()
    excludes = {n.lower() for n in target.get("exclude_names", [])}
    if lower in excludes:
        return False
    ext = os.path.splitext(lower)[1]
    if ext in {e.lower() for e in target.get("extensions", [])}:
        return True
    if ext == ".zip":
        prefixes = [p.lower() for p in target.get("zip_prefixes", [])]
        return any(lower.startswith(p) for p in prefixes)
    return False


def _load_archive_manifest(manifest_path: str) -> dict:
    if os.path.isfile(manifest_path):
        try:
            with open(manifest_path, "r", encoding="utf-8") as f:
                data = json.load(f)
            if isinstance(data, dict) and isinstance(data.get("entries"), list):
                return data
        except Exception:
            pass
    return {
        "schema_version": 1,
        "updated_at_utc": _utc_now_iso(),
        "total_files": 0,
        "total_bytes": 0,
        "total_mb": 0.0,
        "entries": [],
    }


def archive_builds(
    registry: dict,
    dry_run: bool = False,
    target_ids: list | None = None,
    quiet: bool = False,
) -> dict:
    eco = registry["ecosystem"]
    manifest_path = eco["archive_manifest_path"]
    targets = eco.get("archive_targets", [])
    if target_ids:
        wanted = set(target_ids)
        targets = [t for t in targets if t["id"] in wanted]

    manifest = _load_archive_manifest(manifest_path)
    existing_by_archive = {
        os.path.normcase(os.path.abspath(e["archive_path"])): e
        for e in manifest.get("entries", [])
        if e.get("archive_path")
    }

    planned = []
    moved = []
    errors = []

    for target in targets:
        src_dir = target["source_dir"]
        dst_dir = target["archive_dir"]
        if not os.path.isdir(src_dir):
            continue
        try:
            entries = sorted(os.scandir(src_dir), key=lambda e: e.name.lower())
        except OSError as exc:
            errors.append(f"Cannot scan {src_dir}: {exc}")
            continue

        for entry in entries:
            if not entry.is_file():
                continue
            if not _matches_archive_target(entry.name, target):
                continue
            src_path = entry.path
            size_bytes = entry.stat().st_size
            planned.append((target["id"], src_path, dst_dir, size_bytes))

    if not quiet:
        mode = "DRY-RUN" if dry_run else "APPLY"
        print("=" * 88)
        print(f"EB STUDIO BUILD ARCHIVER [{mode}]")
        print("=" * 88)

    if not planned:
        if not quiet:
            print("  [OK] No loose compiled build binaries found to archive.")
            print(f"  Manifest: {manifest_path} ({manifest.get('total_files', 0)} preserved files, {manifest.get('total_mb', 0.0):.2f} MB)")
            print("=" * 88)
        return {
            "moved_count": 0,
            "moved_bytes": 0,
            "manifest_path": manifest_path,
            "total_manifest_files": manifest.get("total_files", 0),
            "total_manifest_mb": manifest.get("total_mb", 0.0),
            "errors": errors,
        }

    total_planned_bytes = sum(item[3] for item in planned)
    if dry_run:
        if not quiet:
            for tid, src_path, dst_dir, sz in planned:
                print(f"  [PLAN:{tid}] {os.path.basename(src_path)} ({sz / (1024 * 1024):.2f} MB) -> {dst_dir}")
            print("-" * 88)
            print(f"  Planned archival: {len(planned)} file(s), {total_planned_bytes / (1024 * 1024):.2f} MB (no files moved in dry-run)")
            print("=" * 88)
        return {
            "moved_count": 0,
            "planned_count": len(planned),
            "planned_bytes": total_planned_bytes,
            "manifest_path": manifest_path,
            "errors": errors,
        }

    moved_bytes = 0
    for tid, src_path, dst_dir, sz in planned:
        try:
            os.makedirs(dst_dir, exist_ok=True)
            src_sha = _sha256_file(src_path)
            src_mtime = _utc_mtime_iso(src_path)
            base = os.path.basename(src_path)
            dst_path = os.path.join(dst_dir, base)

            deduplicated = False
            if os.path.exists(dst_path):
                dst_sha = _sha256_file(dst_path)
                if dst_sha == src_sha:
                    deduplicated = True
                else:
                    stem, ext = os.path.splitext(base)
                    stamp = datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%d_%H%M%S")
                    dst_path = os.path.join(dst_dir, f"{stem}_{stamp}{ext}")

            if not deduplicated:
                shutil.copy2(src_path, dst_path)
                verify_sha = _sha256_file(dst_path)
                verify_size = os.path.getsize(dst_path)
                if verify_sha != src_sha or verify_size != sz:
                    if os.path.exists(dst_path):
                        os.remove(dst_path)
                    raise IOError(f"SHA-256 verification failed for {base}")

            os.remove(src_path)
            moved_bytes += sz
            rec = {
                "target_id": tid,
                "filename": os.path.basename(dst_path),
                "original_path": src_path,
                "archive_path": dst_path,
                "size_bytes": sz,
                "size_mb": round(sz / (1024 * 1024), 2),
                "sha256": src_sha,
                "modified_time_utc": src_mtime,
                "archived_at_utc": _utc_now_iso(),
            }
            existing_by_archive[os.path.normcase(os.path.abspath(dst_path))] = rec
            moved.append(rec)
            if not quiet:
                tag = "DEDUP" if deduplicated else "MOVED"
                print(f"  [{tag}:{tid}] {base} ({sz / (1024 * 1024):.2f} MB) sha256={src_sha[:12]}...")
        except Exception as exc:
            errors.append(f"Failed archiving {src_path}: {exc}")
            if not quiet:
                print(f"  [ERROR] {src_path}: {exc}")

    all_entries = sorted(
        existing_by_archive.values(),
        key=lambda r: (r.get("target_id", ""), r.get("filename", "").lower()),
    )
    total_bytes = sum(int(e.get("size_bytes", 0)) for e in all_entries)
    manifest = {
        "schema_version": 1,
        "updated_at_utc": _utc_now_iso(),
        "total_files": len(all_entries),
        "total_bytes": total_bytes,
        "total_mb": round(total_bytes / (1024 * 1024), 2),
        "entries": all_entries,
    }
    os.makedirs(os.path.dirname(manifest_path), exist_ok=True)
    with open(manifest_path, "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=2, ensure_ascii=False)
        f.write("\n")

    if not quiet:
        print("-" * 88)
        print(
            f"  Archived this run: {len(moved)} file(s), {moved_bytes / (1024 * 1024):.2f} MB | "
            f"Manifest total: {manifest['total_files']} file(s), {manifest['total_mb']:.2f} MB"
        )
        print(f"  Manifest saved: {manifest_path}")
        print("=" * 88)

    return {
        "moved_count": len(moved),
        "moved_bytes": moved_bytes,
        "manifest_path": manifest_path,
        "total_manifest_files": manifest["total_files"],
        "total_manifest_mb": manifest["total_mb"],
        "errors": errors,
    }


def _read_version_file(vspec: dict) -> tuple:
    """Return (version_name, version_code, error_msg) from a single version file."""
    path = vspec["path"]
    vtype = vspec["type"]
    if not os.path.isfile(path):
        return None, None, f"Missing file: {path}"
    try:
        with open(path, "r", encoding="utf-8", errors="replace") as f:
            txt = f.read()
    except OSError as exc:
        return None, None, str(exc)

    if vtype == "godot_export_presets":
        cm = re.search(r"version/code=(\d+)", txt)
        nm = re.search(r'version/name="([^"]+)"', txt)
        return (nm.group(1) if nm else None, int(cm.group(1)) if cm else None, None)

    if vtype == "gdscript_constants":
        nm = re.search(r'const CURRENT_GAME_VERSION:\s*String\s*=\s*"([^"]+)"', txt)
        cm = re.search(r"const CURRENT_VERSION_CODE:\s*int\s*=\s*(\d+)", txt)
        return (nm.group(1) if nm else None, int(cm.group(1)) if cm else None, None)

    if vtype == "python_fallback_tuple":
        m = re.search(r'fallback_code,\s*fallback_name\s*=\s*(\d+),\s*"([^"]+)"', txt)
        return (m.group(2) if m else None, int(m.group(1)) if m else None, None)

    if vtype == "gradle_kts":
        cm = re.search(r"versionCode\s*=\s*(\d+)", txt)
        nm = re.search(r'versionName\s*=\s*"([^"]+)"', txt)
        return (nm.group(1) if nm else None, int(cm.group(1)) if cm else None, None)

    if vtype == "json_dashdog_manifest":
        data = json.loads(txt)
        android = data.get("android", {})
        return (
            str(android.get("version_name")) if android.get("version_name") is not None else None,
            int(android.get("version_code")) if android.get("version_code") is not None else None,
            None,
        )

    if vtype == "python_dashdog_publish":
        m = re.search(r'--release-name",\s*default="([^"]+)"', txt)
        return (m.group(1) if m else None, None, None)

    if vtype == "json_pc_bridge_latest":
        data = json.loads(txt)
        return (str(data.get("version")) if data.get("version") else None, None, None)

    if vtype == "json_generic_version":
        data = json.loads(txt)
        return (
            data.get("version_name") or data.get("version"),
            int(data["version_code"]) if "version_code" in data else None,
            None,
        )

    return None, None, f"Unsupported version file type: {vtype}"


def _transform_version_file(
    vspec: dict,
    new_version: str,
    new_code: int,
    notes_en: str = "",
    notes_tr: str = "",
    bridge_version: str | None = None,
) -> tuple:
    """Return (original_text, updated_text, status_note) without writing to disk."""
    path = vspec["path"]
    vtype = vspec["type"]
    scope = vspec.get("scope", "android")

    if scope == "bridge" and not bridge_version:
        return None, None, "skipped (pc_bridge unchanged; pass --bridge-version to bump)"

    if not os.path.isfile(path):
        raise FileNotFoundError(f"Declared version file missing: {path}")

    with open(path, "r", encoding="utf-8") as f:
        orig = f.read()

    if vtype == "godot_export_presets":
        updated, n1 = re.subn(r"version/code=\d+", f"version/code={new_code}", orig)
        updated, n2 = re.subn(r'version/name="[^"]+"', f'version/name="{new_version}"', updated)
        if n1 == 0 or n2 == 0:
            raise ValueError(f"Could not match version/code or version/name in {path}")
        return orig, updated, f"updated {n1} code + {n2} name field(s)"

    if vtype == "gdscript_constants":
        updated, n1 = re.subn(
            r'(const CURRENT_GAME_VERSION:\s*String\s*=\s*")[^"]+(")',
            rf"\g<1>{new_version}\g<2>",
            orig,
        )
        updated, n2 = re.subn(
            r"(const CURRENT_VERSION_CODE:\s*int\s*=\s*)\d+",
            rf"\g<1>{new_code}",
            updated,
        )
        if n1 == 0 or n2 == 0:
            raise ValueError(f"Could not match CURRENT_GAME_VERSION / CURRENT_VERSION_CODE in {path}")
        return orig, updated, "updated GDScript version constants"

    if vtype == "python_fallback_tuple":
        updated, n1 = re.subn(
            r'(fallback_code,\s*fallback_name\s*=\s*)\d+,\s*"[^"]+"',
            rf'\g<1>{new_code}, "{new_version}"',
            orig,
        )
        if n1 == 0:
            raise ValueError(f"Could not match fallback_code, fallback_name tuple in {path}")
        return orig, updated, "updated fallback version tuple"

    if vtype == "gradle_kts":
        updated, n1 = re.subn(r"(versionCode\s*=\s*)\d+", rf"\g<1>{new_code}", orig)
        updated, n2 = re.subn(r'(versionName\s*=\s*")[^"]+(")', rf"\g<1>{new_version}\g<2>", updated)
        if n1 == 0 or n2 == 0:
            raise ValueError(f"Could not match versionCode or versionName in {path}")
        return orig, updated, "updated Gradle versionCode & versionName"

    if vtype == "json_dashdog_manifest":
        data = json.loads(orig)
        data.setdefault("android", {})
        data["android"]["version_name"] = new_version
        data["android"]["version_code"] = int(new_code)
        note = "updated android.version_name & android.version_code"
        if bridge_version:
            data.setdefault("pc_bridge", {})
            data["pc_bridge"]["version"] = bridge_version
            note += f" + pc_bridge.version={bridge_version}"
        updated = json.dumps(data, indent=2, ensure_ascii=False) + "\n"
        return orig, updated, note

    if vtype == "python_dashdog_publish":
        updated, n1 = re.subn(
            r'(--release-name",\s*default=")[^"]+(")',
            rf"\g<1>{new_version}\g<2>",
            orig,
        )
        if n1 == 0:
            raise ValueError(f"Could not match --release-name default in {path}")
        if notes_en:
            safe_en = notes_en.replace("\\", "\\\\").replace('"', '\\"')
            updated = re.sub(
                r'(notes_en=")[^"]*(")',
                lambda m: f'{m.group(1)}DashDog v{new_version}: {safe_en}{m.group(2)}',
                updated,
                count=1,
            )
        if notes_tr:
            safe_tr = notes_tr.replace("\\", "\\\\").replace('"', '\\"')
            updated = re.sub(
                r'(notes_tr=")[^"]*(")',
                lambda m: f'{m.group(1)}DashDog v{new_version}: {safe_tr}{m.group(2)}',
                updated,
                count=1,
            )
        return orig, updated, "updated publish_play.py release-name & notes"

    if vtype == "json_pc_bridge_latest":
        data = json.loads(orig)
        data["version"] = bridge_version
        data["releaseDate"] = _today_iso()
        updated = json.dumps(data, indent=2, ensure_ascii=False) + "\n"
        return orig, updated, f"updated pc_bridge latest.json -> {bridge_version}"

    if vtype == "json_generic_version":
        data = json.loads(orig)
        data["version_name"] = new_version
        data["version_code"] = int(new_code)
        updated = json.dumps(data, indent=2, ensure_ascii=False) + "\n"
        return orig, updated, "updated generic version JSON"

    raise ValueError(f"Unknown version file type: {vtype}")


def _print_compact_diff(path: str, orig: str, updated: str, max_lines: int = 16) -> None:
    if orig == updated:
        print(f"    [UNCHANGED] {path}")
        return
    diff = list(
        difflib.unified_diff(
            orig.splitlines(),
            updated.splitlines(),
            fromfile=f"a/{os.path.basename(path)}",
            tofile=f"b/{os.path.basename(path)}",
            lineterm="",
            n=1,
        )
    )
    print(f"    [DIFF] {path}")
    for line in diff[:max_lines]:
        print(f"      {line}")
    if len(diff) > max_lines:
        print(f"      ... ({len(diff) - max_lines} more diff line(s))")


def _update_html_version_markers(content: str, app_id: str, new_version: str, new_code: int) -> tuple:
    """Update <!-- eb:version:<app_id> --> markers and data-eb-version="<app_id>" spans."""
    count = 0

    def _repl_ver_comment(m: re.Match) -> str:
        nonlocal count
        count += 1
        inner = m.group(2)
        val = f"v{new_version}" if inner.strip().lower().startswith("v") else new_version
        return f"{m.group(1)}{val}{m.group(3)}"

    updated = re.sub(
        rf"(<!--\s*eb:version:{re.escape(app_id)}\s*-->)(.*?)(<!--\s*/eb:version:{re.escape(app_id)}\s*-->)",
        _repl_ver_comment,
        content,
        flags=re.DOTALL,
    )

    def _repl_code_comment(m: re.Match) -> str:
        nonlocal count
        count += 1
        return f"{m.group(1)}{new_code}{m.group(3)}"

    updated = re.sub(
        rf"(<!--\s*eb:version-code:{re.escape(app_id)}\s*-->)(.*?)(<!--\s*/eb:version-code:{re.escape(app_id)}\s*-->)",
        _repl_code_comment,
        updated,
        flags=re.DOTALL,
    )

    def _repl_data_attr(m: re.Match) -> str:
        nonlocal count
        count += 1
        inner = m.group(2)
        val = f"v{new_version}" if inner.strip().lower().startswith("v") else new_version
        return f"{m.group(1)}{val}{m.group(3)}"

    updated = re.sub(
        rf'(<[a-zA-Z0-9_-]+\b[^>]*\bdata-eb-version=["\']{re.escape(app_id)}["\'][^>]*>)([^<]*)(</[a-zA-Z0-9_-]+>)',
        _repl_data_attr,
        updated,
    )

    return updated, count


def _update_llms_text(content: str, app: dict, new_version: str, new_code: int) -> tuple:
    app_id = app["id"]
    display = app["display_name"]
    updated, marker_hits = _update_html_version_markers(content, app_id, new_version, new_code)
    pattern_hits = 0

    updated, n_date = re.subn(
        r"(?m)^(Last updated:\s*)\d{4}-\d{2}-\d{2}$",
        rf"\g<1>{_today_iso()}",
        updated,
    )
    pattern_hits += n_date

    updated, n_inline = re.subn(
        rf"({re.escape(display)}\s+v)\d+\.\d+\.\d+",
        rf"\g<1>{new_version}",
        updated,
    )
    pattern_hits += n_inline

    section_re = re.compile(
        rf"(###\s+\d+\.\d+\s+{re.escape(display)}[^\n]*\n)(.*?)(?=\n###\s+|\n##\s+|\Z)",
        re.DOTALL,
    )
    m = section_re.search(updated)
    if m:
        body = m.group(2)
        body_new, n_rel = re.subn(
            r"(-\s*Current Release:\s*v)\d+\.\d+\.\d+\s*\(versionCode\s+\d+\)",
            rf"\g<1>{new_version} (versionCode {new_code})",
            body,
        )
        if n_rel > 0:
            pattern_hits += n_rel
            updated = updated[: m.start(2)] + body_new + updated[m.end(2) :]
        elif "Current Release:" not in body:
            insert_line = f"- Current Release: v{new_version} (versionCode {new_code})\n"
            updated = updated[: m.start(2)] + insert_line + body + updated[m.end(2) :]
            pattern_hits += 1

    return updated, marker_hits + pattern_hits


def _truncate_play_notes(text: str, limit: int = 500) -> str:
    clean = re.sub(r"\s+", " ", text.replace("\u2014", "-").replace("\u2013", "-")).strip()
    if len(clean) <= limit:
        return clean
    return clean[: limit - 3].rstrip() + "..."


def _build_release_kit(
    app: dict,
    new_version: str,
    new_code: int,
    notes_tr: str,
    notes_en: str,
    notes_es: str | None = None,
    notes_pt: str | None = None,
    notes_it: str | None = None,
) -> dict:
    app_id = app["id"]
    name = app["display_name"]
    web_url = app["web_propagation"].get("product_url") or "https://www.ebstudyo.com/"
    store_url = app["play_store"].get("store_url") or web_url
    cta_kw = app["social"].get("cta_keyword", "LINK")
    hashtags = " ".join(app["social"].get("hashtags", ["#EBStudyo"]))

    utm_yt_tr = f"{web_url}?utm_source=youtube&utm_medium=community&utm_campaign={app_id}_v{new_version}_tr"
    utm_yt_en = f"{web_url}?utm_source=youtube&utm_medium=community&utm_campaign={app_id}_v{new_version}_en"
    utm_ig = f"{web_url}?utm_source=instagram&utm_medium=reel&utm_campaign={app_id}_v{new_version}"
    utm_tt = f"{web_url}?utm_source=tiktok&utm_medium=bio&utm_campaign={app_id}_v{new_version}"
    utm_social = f"{web_url}?utm_source=social&utm_medium=announcement&utm_campaign={app_id}_v{new_version}"

    clean_tr = notes_tr.replace("\u2014", "-").strip()
    clean_en = notes_en.replace("\u2014", "-").strip()
    clean_es = (notes_es or f"Actualizacion {name} v{new_version}: {clean_en}").replace("\u2014", "-").strip()
    clean_pt = (notes_pt or f"Atualizacao {name} v{new_version}: {clean_en}").replace("\u2014", "-").strip()
    clean_it = (notes_it or f"Aggiornamento {name} v{new_version}: {clean_en}").replace("\u2014", "-").strip()

    play_notes = {
        "tr-TR": _truncate_play_notes(f"{name} v{new_version} yenilikleri: {clean_tr}"),
        "en-US": _truncate_play_notes(f"{name} v{new_version} update: {clean_en}"),
        "es-ES": _truncate_play_notes(clean_es),
        "pt-BR": _truncate_play_notes(clean_pt),
        "it-IT": _truncate_play_notes(clean_it),
    }

    social_posts = {
        "youtube_community_tr": (
            f"{name} v{new_version} (Build {new_code}) yayinda!\n\n"
            f"Bu surumde neler degisti:\n- {clean_tr}\n\n"
            f"Indir veya incele: {utm_yt_tr}\n"
            f"Google Play: {store_url}\n\n"
            f"Linki ve surum detaylarini gormek icin yorumlara '{cta_kw}' yazabilirsin.\n"
            f"{hashtags}"
        ),
        "youtube_community_en": (
            f"{name} v{new_version} (Build {new_code}) is now live!\n\n"
            f"What changed in this release:\n- {clean_en}\n\n"
            f"Check it out: {utm_yt_en}\n"
            f"Google Play: {store_url}\n\n"
            f"Comment '{cta_kw}' below and let us know what you want in the next build.\n"
            f"{hashtags}"
        ),
        "instagram_reel_story": (
            f"{name} v{new_version} guncellemesi cikti!\n"
            f"Yenilik: {clean_tr}\n\n"
            f"Yorumlara '{cta_kw}' yaz, baglantiyi hemen al veya biyografideki ebstudyo.com linkinden dene.\n"
            f"Web: {utm_ig}\n"
            f"{hashtags}"
        ),
        "tiktok_caption": (
            f"{name} v{new_version} guncellemesi geldi! {clean_tr} "
            f"Link profilde (ebstudyo.com) | Yorumlara '{cta_kw}' yaz! {hashtags} #Shorts"
        ),
        "discord_x_announcement": (
            f"[{name} v{new_version} / Build {new_code}]\n"
            f"TR: {clean_tr}\n"
            f"EN: {clean_en}\n"
            f"Web: {utm_social}\n"
            f"Play Store: {store_url}\n"
            f"{hashtags}"
        ),
    }

    return {
        "schema_version": 1,
        "generated_at_utc": _utc_now_iso(),
        "app_id": app_id,
        "display_name": name,
        "package_name": app["package_name"],
        "version": new_version,
        "version_code": int(new_code),
        "store_url": store_url,
        "web_url": web_url,
        "cta_keyword": cta_kw,
        "channels": app["social"].get("channels", []),
        "play_store_whats_new": play_notes,
        "play_store_char_counts": {k: len(v) for k, v in play_notes.items()},
        "social_posts": social_posts,
        "utm_links": {
            "youtube_tr": utm_yt_tr,
            "youtube_en": utm_yt_en,
            "instagram": utm_ig,
            "tiktok": utm_tt,
            "discord_x": utm_social,
        },
    }


def _render_release_kit_markdown(kit: dict) -> str:
    lines = [
        f"# {kit['display_name']} v{kit['version']} (Build {kit['version_code']}) Release Kit",
        "",
        f"- Generated UTC: `{kit['generated_at_utc']}`",
        f"- Package: `{kit['package_name']}`",
        f"- Web URL: {kit['web_url']}",
        f"- Play Store: {kit['store_url']}",
        f"- Comment CTA Keyword: `{kit['cta_keyword']}`",
        "",
        "## Google Play Store What's New (5 Locales, <= 500 chars)",
        "",
    ]
    for locale, text in kit["play_store_whats_new"].items():
        lines.append(f"### {locale} ({len(text)}/500 chars)")
        lines.append("")
        lines.append(text)
        lines.append("")

    lines.extend([
        "## Ready-to-Post Social Announcements",
        "",
        "### YouTube Community Post (TR)",
        "```text",
        kit["social_posts"]["youtube_community_tr"],
        "```",
        "",
        "### YouTube Community Post (EN)",
        "```text",
        kit["social_posts"]["youtube_community_en"],
        "```",
        "",
        "### Instagram Reel / Story Copy",
        "```text",
        kit["social_posts"]["instagram_reel_story"],
        "```",
        "",
        "### TikTok Caption",
        "```text",
        kit["social_posts"]["tiktok_caption"],
        "```",
        "",
        "### Discord / X Announcement",
        "```text",
        kit["social_posts"]["discord_x_announcement"],
        "```",
        "",
    ])
    return "\n".join(lines)


class _HrefExtractor(html.parser.HTMLParser):
    def __init__(self) -> None:
        super().__init__()
        self.hrefs = []

    def handle_starttag(self, tag: str, attrs: list) -> None:
        if tag.lower() == "a":
            for k, v in attrs:
                if k.lower() == "href" and v:
                    self.hrefs.append(v)


def _check_web_internal_links(web_root: str) -> tuple:
    """Read-only scan of public HTML pages in webfutbol for broken internal links."""
    excluded_dirs = {
        ".git", ".github", ".data", ".well-known", "__pycache__",
        "api", "assets", "bolgol", "canli-yonetim", "docs",
        "gizlilik-politikasi", "studio-hub", "tools",
    }
    excluded_files = {"weboyun1.html"}
    root = Path(web_root)
    if not root.is_dir():
        return 0, [f"Missing web directory: {web_root}"]

    pages_scanned = 0
    broken = []
    for html_path in sorted(root.rglob("*.html")):
        rel_parts = html_path.relative_to(root).parts
        if any(part in excluded_dirs for part in rel_parts[:-1]):
            continue
        if html_path.name in excluded_files or html_path.name.startswith("google"):
            continue
        pages_scanned += 1
        try:
            text = html_path.read_text(encoding="utf-8", errors="replace")
        except OSError:
            continue
        parser = _HrefExtractor()
        parser.feed(text)
        for href in parser.hrefs:
            if not href.startswith("/") or href.startswith("//"):
                continue
            clean = href.split("#", 1)[0].split("?", 1)[0]
            if not clean or clean == "/" or clean.startswith("/api/"):
                continue
            target = root / clean.lstrip("/")
            exists = (
                target.is_file()
                or (target.is_dir() and (target / "index.html").is_file())
            )
            if not exists:
                broken.append(f"{html_path.relative_to(root).as_posix()} -> {href}")
    return pages_scanned, broken


def _check_scheduled_tasks() -> list:
    try:
        res = subprocess.run(
            ["schtasks", "/query", "/fo", "CSV", "/nh"],
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=10,
        )
        if res.returncode != 0:
            return []
        matches = []
        pattern = re.compile(r"(eb[_\-\s]?stud(?:io|yo)|bol[_\-\s]?gol|futbol|dashdog)", re.IGNORECASE)
        for line in res.stdout.splitlines():
            if pattern.search(line):
                matches.append(line.strip())
        return matches
    except Exception:
        return []


def run_doctor(registry: dict, strict: bool = False) -> int:
    eco = registry["ecosystem"]
    web_root = eco["web_repo_path"]
    manifest_path = eco["archive_manifest_path"]
    games_json_path = os.path.join(web_root, "api", "games.json")
    games_map = {}
    if os.path.isfile(games_json_path):
        try:
            with open(games_json_path, "r", encoding="utf-8") as f:
                gdata = json.load(f)
            for item in gdata.get("games", []):
                if item.get("id"):
                    games_map[item["id"]] = item
        except Exception:
            pass

    llms_texts = {}
    for fname in ("llms.txt", "llms-full.txt"):
        p = os.path.join(web_root, fname)
        if os.path.isfile(p):
            with open(p, "r", encoding="utf-8", errors="replace") as f:
                llms_texts[fname] = f.read()

    counts = {"OK": 0, "DRIFT": 0, "WARN": 0, "FAIL": 0}
    remediations = []

    def report(level: str, area: str, msg: str, fix: str | None = None) -> None:
        counts[level] += 1
        print(f"  [{level:<5}] {area:<24} {msg}")
        if fix and fix not in remediations:
            remediations.append(fix)

    print("=" * 96)
    print(f"EB STUDIO ECOSYSTEM DOCTOR  |  UTC {_utc_now_iso()}")
    print("=" * 96)

    print("\n[1] APP VERSION & PROPAGATION DRIFT")
    app_versions = {}
    for app_id, app in registry.get("apps", {}).items():
        if app_id.startswith("_"):
            continue
        android_readings = []
        for vspec in app.get("version_files", []):
            vname, vcode, err = _read_version_file(vspec)
            if err:
                report("FAIL", app_id, f"{os.path.basename(vspec['path'])}: {err}")
                continue
            if vspec.get("scope", "android") == "android":
                android_readings.append((os.path.basename(vspec["path"]), vname, vcode))

        if not android_readings:
            report("FAIL", app_id, "No readable android version files")
            continue

        primary_name = android_readings[0][1]
        primary_code = android_readings[0][2]
        app_versions[app_id] = (primary_name, primary_code)

        internal_mismatch = []
        for fname, vn, vc in android_readings[1:]:
            if vn and vn != primary_name:
                internal_mismatch.append(f"{fname} name={vn} != {primary_name}")
            if vc is not None and primary_code is not None and vc != primary_code:
                internal_mismatch.append(f"{fname} code={vc} != {primary_code}")

        if internal_mismatch:
            report(
                "DRIFT",
                app_id,
                f"Internal version mismatch: {'; '.join(internal_mismatch)}",
                f".\\eb.bat release {app_id} --version {primary_name} --code {primary_code} --notes-tr \"...\" --notes-en \"...\" --apply",
            )
        else:
            report("OK", app_id, f"Internal version files synced at v{primary_name} (code {primary_code})")

        web_prop = app.get("web_propagation", {})
        vjson = web_prop.get("version_json_path")
        if vjson:
            if not os.path.isfile(vjson):
                report("FAIL", f"{app_id}:web_ver", f"Missing {vjson}")
            else:
                with open(vjson, "r", encoding="utf-8") as f:
                    vd = json.load(f)
                wn = str(vd.get("version_name", ""))
                wc = vd.get("version_code")
                if wn != primary_name or wc != primary_code:
                    report(
                        "DRIFT",
                        f"{app_id}:version.json",
                        f"webfutbol/api/version.json is v{wn} (code {wc}) vs app v{primary_name} (code {primary_code})",
                        f".\\eb.bat release {app_id} --version {primary_name} --code {primary_code} --notes-tr \"...\" --notes-en \"...\" --apply",
                    )
                else:
                    report("OK", f"{app_id}:version.json", f"Synced at v{wn} (code {wc})")

        gid = web_prop.get("games_json_id")
        if gid:
            entry = games_map.get(gid)
            if not entry:
                report("DRIFT", f"{app_id}:games.json", f"Entry '{gid}' missing from webfutbol/api/games.json")
            else:
                gv = entry.get("version")
                gc = entry.get("version_code")
                if str(gv) != str(primary_name) or (gc is not None and primary_code is not None and int(gc) != int(primary_code)):
                    report(
                        "DRIFT",
                        f"{app_id}:games.json",
                        f"games.json has version={gv} code={gc} vs app v{primary_name} (code {primary_code})",
                        f".\\eb.bat release {app_id} --version {primary_name} --code {primary_code} --notes-tr \"...\" --notes-en \"...\" --apply",
                    )
                else:
                    report("OK", f"{app_id}:games.json", f"Synced at v{gv} (code {gc})")

        for llm_name, llm_txt in llms_texts.items():
            if primary_name in llm_txt:
                report("OK", f"{app_id}:{llm_name}", f"Mentions v{primary_name}")
            else:
                report(
                    "DRIFT",
                    f"{app_id}:{llm_name}",
                    f"Does not mention current version v{primary_name}",
                    f".\\eb.bat release {app_id} --version {primary_name} --code {primary_code} --notes-tr \"...\" --notes-en \"...\" --apply",
                )

        live_mirror = app.get("live_mirror_path")
        if live_mirror and os.path.isdir(live_mirror):
            live_cfg = os.path.join(live_mirror, "export_presets.cfg")
            lv, lc, lerr = _read_version_file({"path": live_cfg, "type": "godot_export_presets"})
            if lerr:
                report("WARN", f"{app_id}:futbol_live", lerr)
            elif lv != primary_name or lc != primary_code:
                report(
                    "DRIFT",
                    f"{app_id}:futbol_live",
                    f"futbol_live is v{lv} (code {lc}) vs futbol v{primary_name} (code {primary_code})",
                )
            else:
                report("OK", f"{app_id}:futbol_live", f"Synced at v{lv} (code {lc})")

    print("\n[2] COUNCIL BOARD SYNC")
    boards = eco.get("council_boards", [])
    board_contents = []
    for bpath in boards:
        if os.path.isfile(bpath):
            with open(bpath, "r", encoding="utf-8", errors="replace") as f:
                board_contents.append((bpath, f.read()))
        else:
            report("FAIL", "COUNCIL_BOARD", f"Missing {bpath}")
    if len(board_contents) >= 2:
        if board_contents[0][1] == board_contents[1][1]:
            report("OK", "COUNCIL_BOARD", "futbol/COUNCIL_BOARD.md and Documents/COUNCIL_BOARD.md are identical")
        else:
            report("DRIFT", "COUNCIL_BOARD", "futbol/COUNCIL_BOARD.md differs from Documents/COUNCIL_BOARD.md")
    if board_contents:
        top_text = board_contents[0][1][:4000]
        for app_id, (vname, _vcode) in app_versions.items():
            if vname and vname in top_text:
                report("OK", f"board:{app_id}", f"COUNCIL_BOARD references v{vname}")
            else:
                report("DRIFT", f"board:{app_id}", f"COUNCIL_BOARD header does not mention v{vname}")

    print("\n[3] WEB INTERNAL LINKS")
    scanned, broken = _check_web_internal_links(web_root)
    if broken:
        report("FAIL", "webfutbol:links", f"{len(broken)} broken internal link(s) across {scanned} HTML pages (first: {broken[0]})")
    else:
        report("OK", "webfutbol:links", f"0 broken internal links across {scanned} public HTML pages")

    print("\n[4] SECRET HYGIENE & REPO BINARY BLOAT")
    eco_state = eb_studio.collect_ecosystem_state()
    for r in eco_state["repos"]:
        if r["tracked_secrets"]:
            report("FAIL", f"secrets:{r['id']}", f"Tracked secrets detected: {', '.join(r['tracked_secrets'])}")
        else:
            report("OK", f"secrets:{r['id']}", "0 tracked secrets")
        bloat = r["root_binary_bloat"]
        if bloat["mb"] >= 50.0:
            report(
                "WARN",
                f"bloat:{r['id']}",
                f"{bloat['mb']:.2f} MB ({bloat['count']} file(s)) in repo root",
                ".\\eb.bat archive-builds",
            )
        else:
            report("OK", f"bloat:{r['id']}", f"{bloat['mb']:.2f} MB ({bloat['count']} file(s)) in repo root")

    print("\n[5] RELEASE ARCHIVE MANIFEST INTEGRITY")
    if not os.path.isfile(manifest_path):
        report("WARN", "archive_manifest", f"Manifest not found yet at {manifest_path}", ".\\eb.bat archive-builds")
    else:
        manifest = _load_archive_manifest(manifest_path)
        entries = manifest.get("entries", [])
        missing = 0
        size_bad = 0
        for e in entries:
            ap = e.get("archive_path", "")
            if not ap or not os.path.isfile(ap):
                missing += 1
            elif os.path.getsize(ap) != int(e.get("size_bytes", -1)):
                size_bad += 1
        if missing or size_bad:
            report("FAIL", "archive_manifest", f"{missing} missing file(s), {size_bad} size mismatch(es) out of {len(entries)}")
        else:
            report(
                "OK",
                "archive_manifest",
                f"All {len(entries)} archived build(s) verified on disk ({manifest.get('total_mb', 0.0):.2f} MB)",
            )

    print("\n[6] SCHEDULED TASKS")
    tasks = _check_scheduled_tasks()
    if tasks:
        report("OK", "scheduler", f"Found {len(tasks)} EB Studio scheduled task(s)")
    else:
        report("WARN", "scheduler", "No EB Studio / Futbol Windows scheduled tasks registered")

    print("\n" + "-" * 96)
    print(
        f"DOCTOR SUMMARY: {counts['OK']} OK | {counts['DRIFT']} DRIFT | "
        f"{counts['WARN']} WARN | {counts['FAIL']} FAIL"
    )
    if remediations:
        print("RECOMMENDED ACTIONS:")
        for cmd in remediations:
            print(f"  -> {cmd}")
    print("=" * 96)

    if counts["FAIL"] > 0:
        return 1
    if strict and (counts["DRIFT"] > 0 or counts["WARN"] > 0):
        return 1
    return 0


def _run_cmd(cmd: list, cwd: str, timeout: int = 180) -> tuple:
    t0 = time.monotonic()
    res = subprocess.run(
        cmd,
        cwd=cwd,
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        timeout=timeout,
    )
    return res.returncode, res.stdout, res.stderr, time.monotonic() - t0


def _probe_url(url: str, timeout: int = 15) -> tuple:
    req = urllib.request.Request(url, headers={"User-Agent": "EB-Studio-Release-Engine/1.0"})
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            body = resp.read().decode("utf-8", errors="replace")
            return resp.status, body, None
    except urllib.error.HTTPError as exc:
        return exc.code, "", str(exc)
    except Exception as exc:
        return 0, "", str(exc)


def run_release(args: argparse.Namespace, registry: dict) -> int:
    app_id = args.app_id
    apps = registry.get("apps", {})
    if app_id not in apps or app_id.startswith("_"):
        valid = [k for k in apps.keys() if not k.startswith("_")]
        print(f"[ERROR] Unknown app_id '{app_id}'. Registered apps: {', '.join(valid)}")
        return 1

    if not re.match(r"^\d+\.\d+\.\d+$", args.version):
        print(f"[ERROR] Invalid semantic version '{args.version}'. Expected X.Y.Z (e.g. 1.2.1)")
        return 1
    if args.code <= 0:
        print(f"[ERROR] --code must be a positive integer (got {args.code})")
        return 1

    if args.dry_run and args.apply:
        print("[ERROR] Cannot combine --dry-run and --apply.")
        return 1
    dry_run = not args.apply
    app = apps[app_id]
    web_prop = app.get("web_propagation", {})
    web_repo = web_prop.get("web_repo_path")
    affected_repos = [app["repo_path"]]

    mode_label = "DRY-RUN (ZERO MUTATIONS)" if dry_run else "APPLY"
    print("=" * 96)
    print(f"EB STUDIO UNIFIED RELEASE ENGINE [{mode_label}]")
    print(f"App: {app['display_name']} ({app_id}) | Package: {app['package_name']}")
    print(f"Target Version: v{args.version} (code {args.code})")
    print("=" * 96)

    # STAGE 1: Pre-Flight & Archive
    print("\n[Stage 1/8] Pre-Flight Security & Loose Build Archival")
    for label, rpath in [("app", app["repo_path"]), ("web", web_repo)]:
        if not rpath or not os.path.isdir(rpath):
            print(f"  [FAIL] Missing {label} directory: {rpath}")
            return 1
        ok_ls, ls_out, _ = eb_studio._run_git(rpath, ["ls-files"])
        if ok_ls and ls_out:
            leaks = [rel for rel in ls_out.splitlines() if eb_studio._is_secret_path(rel)]
            if leaks:
                print(f"  [ABORT] Tracked secret(s) detected in {rpath}: {', '.join(leaks)}")
                return 1
        print(f"  [OK] Secret hygiene clean: {rpath}")

    archive_target_ids = [
        t["id"]
        for t in registry["ecosystem"].get("archive_targets", [])
        if os.path.normcase(os.path.abspath(t["source_dir"])) == os.path.normcase(os.path.abspath(app["repo_path"]))
    ]
    if archive_target_ids:
        arch_res = archive_builds(registry, dry_run=dry_run, target_ids=archive_target_ids, quiet=True)
        if arch_res.get("errors"):
            print(f"  [ABORT] Build archival error: {arch_res['errors']}")
            return 1
        if dry_run:
            p_cnt = arch_res.get("planned_count", 0)
            p_mb = arch_res.get("planned_bytes", 0) / (1024 * 1024)
            print(f"  [OK] Loose build scan: {p_cnt} file(s) ({p_mb:.2f} MB) queued for archival")
        else:
            m_cnt = arch_res.get("moved_count", 0)
            m_mb = arch_res.get("moved_bytes", 0) / (1024 * 1024)
            print(f"  [OK] Archived {m_cnt} loose build(s) ({m_mb:.2f} MB)")
    else:
        print(f"  [OK] No root archive target bloat registered for {app_id}")

    # STAGE 2: App Version Sync
    print("\n[Stage 2/8] Atomic App Version Sync")
    pending_app_writes = []
    try:
        for vspec in app.get("version_files", []):
            orig, updated, note = _transform_version_file(
                vspec,
                new_version=args.version,
                new_code=args.code,
                notes_en=args.notes_en,
                notes_tr=args.notes_tr,
                bridge_version=args.bridge_version,
            )
            if orig is None:
                print(f"  [SKIP] {vspec['path']} -> {note}")
                continue
            pending_app_writes.append((vspec["path"], orig, updated, note))
            print(f"  [{'PLAN' if dry_run else 'SYNC'}] {os.path.basename(vspec['path'])}: {note}")
            if dry_run:
                _print_compact_diff(vspec["path"], orig, updated)
    except Exception as exc:
        print(f"  [ABORT] Stage 2 failed (zero files written): {exc}")
        return 1

    if not dry_run:
        for path, _orig, updated, _note in pending_app_writes:
            with open(path, "w", encoding="utf-8") as f:
                f.write(updated)
        print(f"  [OK] Atomically wrote {len(pending_app_writes)} version file(s).")

    # STAGE 3: Website & Cross-Link Propagation
    print("\n[Stage 3/8] Website & Cross-Link Propagation")
    pending_web_writes = []

    vjson_path = web_prop.get("version_json_path")
    if vjson_path and os.path.isfile(vjson_path):
        with open(vjson_path, "r", encoding="utf-8") as f:
            orig_vj = f.read()
        vdata = json.loads(orig_vj)
        vdata["version_code"] = int(args.code)
        vdata["version_name"] = args.version
        new_vj = json.dumps(vdata, indent=2, ensure_ascii=False) + "\n"
        pending_web_writes.append((vjson_path, orig_vj, new_vj, "api/version.json synced"))

    gjson_path = web_prop.get("games_json_path")
    gid = web_prop.get("games_json_id")
    if gjson_path and gid and os.path.isfile(gjson_path):
        with open(gjson_path, "r", encoding="utf-8") as f:
            orig_gj = f.read()
        gdata = json.loads(orig_gj)
        found_game = False
        for item in gdata.get("games", []):
            if item.get("id") == gid:
                item["version"] = args.version
                item["version_code"] = int(args.code)
                found_game = True
                break
        if found_game:
            gdata["updated_at"] = _today_iso()
            new_gj = json.dumps(gdata, indent=2, ensure_ascii=False) + "\n"
            pending_web_writes.append((gjson_path, orig_gj, new_gj, f"api/games.json[{gid}] synced"))
        else:
            print(f"  [WARN] games_json_id '{gid}' not found in {gjson_path}")

    for llm_path in web_prop.get("llms_files", []):
        if not os.path.isfile(llm_path):
            print(f"  [WARN] Missing LLM discovery file: {llm_path}")
            continue
        with open(llm_path, "r", encoding="utf-8") as f:
            orig_llm = f.read()
        new_llm, hits = _update_llms_text(orig_llm, app, args.version, args.code)
        if new_llm != orig_llm:
            pending_web_writes.append((llm_path, orig_llm, new_llm, f"{hits} version/date update(s)"))
        else:
            print(f"  [OK] {os.path.basename(llm_path)} already up to date")

    for html_path in web_prop.get("html_version_pages", []):
        if not os.path.isfile(html_path):
            print(f"  [WARN] Declared HTML page missing: {html_path}")
            continue
        with open(html_path, "r", encoding="utf-8") as f:
            orig_html = f.read()
        new_html, hits = _update_html_version_markers(orig_html, app_id, args.version, args.code)
        rel_html = os.path.relpath(html_path, web_repo) if web_repo else html_path
        if hits > 0 and new_html != orig_html:
            pending_web_writes.append((html_path, orig_html, new_html, f"{hits} eb:version marker(s) updated"))
        elif hits > 0:
            print(f"  [OK] {rel_html}: {hits} marker(s) already at v{args.version}")
        else:
            print(f"  [INFO] {rel_html}: 0 eb:version:{app_id} markers present (skipped raw prose)")

    for path, orig, updated, note in pending_web_writes:
        print(f"  [{'PLAN' if dry_run else 'SYNC'}] {os.path.basename(path)}: {note}")
        if dry_run:
            _print_compact_diff(path, orig, updated)

    if not dry_run and pending_web_writes:
        for path, _orig, updated, _note in pending_web_writes:
            with open(path, "w", encoding="utf-8") as f:
                f.write(updated)
        if web_repo and web_repo not in affected_repos:
            affected_repos.append(web_repo)
        print(f"  [OK] Updated {len(pending_web_writes)} web file(s).")

    sitemap_script = web_prop.get("sitemap_script")
    if sitemap_script and os.path.isfile(sitemap_script):
        if dry_run:
            print(f"  [PLAN] Would run sitemap refresh: python {sitemap_script}")
        else:
            rc, out, err, elapsed = _run_cmd([sys.executable, sitemap_script], cwd=web_repo)
            if rc != 0:
                print(f"  [ABORT] refresh_sitemap.py failed ({elapsed:.1f}s): {(err or out).strip()}")
                return 1
            print(f"  [OK] refresh_sitemap.py succeeded ({elapsed:.1f}s)")

    # STAGE 4: Release Notes & Social Announcement Kit
    print("\n[Stage 4/8] Release Notes & Social Announcement Kit")
    kit = _build_release_kit(
        app=app,
        new_version=args.version,
        new_code=args.code,
        notes_tr=args.notes_tr,
        notes_en=args.notes_en,
        notes_es=args.notes_es,
        notes_pt=args.notes_pt,
        notes_it=args.notes_it,
    )
    kit_md = _render_release_kit_markdown(kit)
    kit_dir = app["social"].get(
        "release_kit_dir",
        os.path.join(registry["ecosystem"]["automation_repo_path"], "output", "releases"),
    )
    kit_base = f"{app_id}_v{args.version}_release_kit"
    kit_md_path = os.path.join(kit_dir, f"{kit_base}.md")
    kit_json_path = os.path.join(kit_dir, f"{kit_base}.json")

    char_summary = ", ".join(f"{k}={v}/500" for k, v in kit["play_store_char_counts"].items())
    if dry_run:
        print(f"  [PLAN] Play Store 5-locale notes validated: {char_summary}")
        print(f"  [PLAN] Would write: {kit_md_path}")
        print(f"  [PLAN] Would write: {kit_json_path}")
    else:
        os.makedirs(kit_dir, exist_ok=True)
        with open(kit_md_path, "w", encoding="utf-8") as f:
            f.write(kit_md)
        with open(kit_json_path, "w", encoding="utf-8") as f:
            json.dump(kit, f, indent=2, ensure_ascii=False)
            f.write("\n")
        print(f"  [OK] Play Store 5-locale notes validated: {char_summary}")
        print(f"  [OK] Wrote release kit: {kit_md_path}")
        print(f"  [OK] Wrote release kit JSON: {kit_json_path}")

    sync_script = app["social"].get("social_sync_script")
    if args.sync_social:
        if not sync_script or not os.path.isfile(sync_script):
            print(f"  [WARN] --sync-social requested but script not found yet: {sync_script}")
        else:
            sync_cmd = [sys.executable, sync_script, "--kit", kit_json_path]
            if dry_run:
                sync_cmd.append("--dry-run")
                print(f"  [PLAN] Would invoke social sync: {' '.join(sync_cmd)}")
            else:
                rc, out, err, elapsed = _run_cmd(sync_cmd, cwd=os.path.dirname(os.path.dirname(sync_script)))
                if rc != 0:
                    print(f"  [WARN] sync_release_to_social.py returned {rc} ({elapsed:.1f}s): {(err or out).strip()}")
                else:
                    print(f"  [OK] sync_release_to_social.py completed ({elapsed:.1f}s)")
    else:
        print("  [SKIP] Social sync not requested (pass --sync-social to publish/queue).")

    # STAGE 5: Adversarial QA Gate
    print("\n[Stage 5/8] Adversarial QA Gate (Mandatory)")
    qa_cmds = app.get("qa_commands", [])
    if not qa_cmds:
        print("  [WARN] No qa_commands declared for this app in ecosystem_registry.json")
    for qa in qa_cmds:
        cmd = [sys.executable if tok == "{python}" else tok for tok in qa["cmd"]]
        cwd = qa.get("cwd") or app["repo_path"]
        rc, out, err, elapsed = _run_cmd(cmd, cwd=cwd)
        if rc == 0:
            print(f"  [PASS] {qa['name']} ({elapsed:.1f}s)")
        else:
            tail = [ln.strip() for ln in (out + "\n" + err).splitlines() if ln.strip()]
            msg = tail[-1] if tail else f"exit={rc}"
            print(f"  [FAIL] {qa['name']} ({elapsed:.1f}s) -> {msg}")
            print("  [ABORT] Adversarial QA Gate failed! Halting Stages 6-8.")
            return 1

    # STAGE 6: Web Deploy
    print("\n[Stage 6/8] Web Deploy & Live HTTP Probe")
    if not args.deploy_web:
        print("  [SKIP] Web deploy not requested (pass --deploy-web to deploy ebstudyo.com).")
    else:
        deploy_script = web_prop.get("deploy_script")
        if not deploy_script or not os.path.isfile(deploy_script):
            print(f"  [ABORT] Missing web deploy script: {deploy_script}")
            return 1
        if dry_run:
            rc, out, err, elapsed = _run_cmd([sys.executable, deploy_script, "--dry-run"], cwd=web_repo)
            status = "PASS" if rc == 0 else f"WARN(rc={rc})"
            print(f"  [PLAN/{status}] deploy.py --dry-run ({elapsed:.1f}s)")
            for url in web_prop.get("live_verify_urls", []):
                print(f"  [PLAN] Would probe live HTTP endpoint: {url}")
        else:
            rc, out, err, elapsed = _run_cmd([sys.executable, deploy_script], cwd=web_repo, timeout=300)
            if rc != 0:
                print(f"  [ABORT] deploy.py failed ({elapsed:.1f}s): {(err or out).strip()}")
                return 1
            print(f"  [OK] deploy.py finished ({elapsed:.1f}s)")
            for url in web_prop.get("live_verify_urls", []):
                code, _body, perr = _probe_url(url)
                if code == 200:
                    print(f"  [LIVE 200] {url}")
                else:
                    print(f"  [WARN {code}] {url} ({perr})")

    # STAGE 7: Play Store Sync
    print("\n[Stage 7/8] Google Play Store Sync")
    if not args.deploy_play:
        print("  [SKIP] Play Store sync not requested (pass --deploy-play; add --live-play to commit live).")
    else:
        ps = app.get("play_store", {})
        ps_script = ps.get("deploy_script")
        adapter = ps.get("deploy_adapter")
        track = args.track or ps.get("default_track", "internal")
        play_is_live = (not dry_run) and bool(args.live_play)

        if not ps_script or not os.path.isfile(ps_script):
            print(f"  [ABORT] Missing Play Store deploy script: {ps_script}")
            return 1

        if adapter == "bol_gol_play_console":
            if play_is_live and args.aab:
                ps_cmd = [
                    sys.executable,
                    ps_script,
                    "--action", "upload",
                    "--aab", args.aab,
                    "--track", track,
                    "--name", f"{args.code} ({args.version})",
                ]
            else:
                ps_cmd = [sys.executable, ps_script, "--action", "update_listings", "--dry-run"]
        elif adapter == "dashdog_play_publish":
            sa_default = os.path.join(FUTBOL_DIR, "tools", "service_account.json")
            ps_cmd = [
                sys.executable,
                ps_script,
                "--sa", sa_default,
                "--track", track,
                "--release-name", args.version,
            ]
            if args.aab:
                ps_cmd.extend(["--aab", args.aab])
        else:
            ps_cmd = [sys.executable, ps_script, "--dry-run"]

        if not play_is_live:
            print(f"  [SAFETY DRY-RUN] Play Store live commit blocked without --apply --live-play.")
            print(f"  [PLAN] Command: {' '.join(ps_cmd)}")
        else:
            rc, out, err, elapsed = _run_cmd(ps_cmd, cwd=app["repo_path"], timeout=300)
            if rc != 0:
                print(f"  [ABORT] Play Store deploy failed ({elapsed:.1f}s): {(err or out).strip()}")
                return 1
            print(f"  [OK] Play Store deploy completed ({elapsed:.1f}s)")

    # STAGE 8: Git Commit/Tag/Push + Snapshot & Backup
    print("\n[Stage 8/8] Git Tagging, Snapshot & Safe Backup")
    tag_name = f"{app_id}-v{args.version}"
    if args.push_git:
        if dry_run:
            print(f"  [PLAN] Would commit modified files in: {', '.join(affected_repos)}")
            print(f"  [PLAN] Would create tag '{tag_name}' and push to origin")
        else:
            commit_msg = f"release({app_id}): v{args.version} (code {args.code})"
            for repo_path in affected_repos:
                ok_st, st_out, _ = eb_studio._run_git(repo_path, ["status", "--porcelain"])
                if not ok_st or not st_out.strip():
                    print(f"  [SKIP] No git changes to commit in {repo_path}")
                    continue
                ok_add, _, err_add = eb_studio._run_git(repo_path, ["add", "-A"])
                if not ok_add:
                    print(f"  [ABORT] git add failed in {repo_path}: {err_add}")
                    return 1
                ok_c, _, err_c = eb_studio._run_git(repo_path, ["commit", "-m", commit_msg])
                if not ok_c:
                    print(f"  [ABORT] git commit failed in {repo_path}: {err_c}")
                    return 1
                if os.path.normcase(os.path.abspath(repo_path)) == os.path.normcase(os.path.abspath(app["repo_path"])):
                    eb_studio._run_git(repo_path, ["tag", "-a", tag_name, "-m", commit_msg])
                ok_p, _, err_p = eb_studio._run_git(repo_path, ["push"])
                if not ok_p:
                    print(f"  [ABORT] git push failed in {repo_path}: {err_p}")
                    return 1
                if os.path.normcase(os.path.abspath(repo_path)) == os.path.normcase(os.path.abspath(app["repo_path"])):
                    eb_studio._run_git(repo_path, ["push", "origin", tag_name])
                print(f"  [OK] Committed and pushed {repo_path}")
    else:
        print(f"  [SKIP] Git commit/tag/push not requested (pass --push-git with --apply to tag {tag_name} and push).")

    if dry_run:
        print("  [PLAN] Would refresh tools/studio_snapshot.json and run safe backup.")
    else:
        eb_studio.cmd_snapshot()
        eb_studio.cmd_backup()

    print("\n" + "=" * 96)
    print(f"RELEASE PIPELINE COMPLETED [{mode_label}] -> {app_id} v{args.version} (code {args.code})")
    print("=" * 96)
    return 0


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="eb_release",
        description="EB Studio Multi-App Release, Doctor & Build Archive Engine",
    )
    sub = parser.add_subparsers(dest="command", required=True)

    p_rel = sub.add_parser("release", help="Run 8-stage release pipeline for any registered app")
    p_rel.add_argument("app_id", help="App ID from config/ecosystem_registry.json (e.g. bol_gol_futbol, dashdog)")
    p_rel.add_argument("--version", required=True, help="Target semantic version X.Y.Z")
    p_rel.add_argument("--code", required=True, type=int, help="Target integer versionCode")
    p_rel.add_argument("--notes-tr", required=True, help="Turkish release notes summary")
    p_rel.add_argument("--notes-en", required=True, help="English release notes summary")
    p_rel.add_argument("--notes-es", default=None, help="Optional Spanish release notes")
    p_rel.add_argument("--notes-pt", default=None, help="Optional Portuguese release notes")
    p_rel.add_argument("--notes-it", default=None, help="Optional Italian release notes")
    p_rel.add_argument("--bridge-version", default=None, help="Optional PC Bridge version bump (DashDog)")
    p_rel.add_argument("--aab", default=None, help="Optional path to compiled AAB for --deploy-play --live-play")
    p_rel.add_argument("--track", default=None, help="Optional Play Store track override")
    p_rel.add_argument("--dry-run", action="store_true", help="Preview all changes without mutating any files (default)")
    p_rel.add_argument("--apply", action="store_true", help="Apply version/web/release-kit updates to disk")
    p_rel.add_argument("--deploy-web", action="store_true", help="Deploy ebstudyo.com and probe live endpoints")
    p_rel.add_argument("--deploy-play", action="store_true", help="Invoke Play Store deployer (dry-run unless --live-play)")
    p_rel.add_argument("--live-play", action="store_true", help="Allow live Play Store commit when combined with --apply --deploy-play")
    p_rel.add_argument("--sync-social", action="store_true", help="Invoke social release sync script")
    p_rel.add_argument("--push-git", action="store_true", help="Commit, tag, and push affected repos (requires --apply)")

    p_doc = sub.add_parser("doctor", help="Check end-to-end drift, links, secrets, archives, and tasks across all apps")
    p_doc.add_argument("--strict", action="store_true", help="Return non-zero exit code on any drift or warning")

    p_arch = sub.add_parser("archive-builds", help="Archive loose root .aab/.apk/.idsig builds with SHA-256 verification")
    p_arch.add_argument("--dry-run", action="store_true", help="Preview files to archive without moving them")
    p_arch.add_argument("--target", action="append", dest="targets", help="Limit to specific archive target id(s)")

    return parser


def main(argv: list | None = None) -> int:
    _ensure_utf8_stdout()
    parser = build_parser()
    args = parser.parse_args(argv)
    registry = load_registry()

    if args.command == "release":
        return run_release(args, registry)
    if args.command == "doctor":
        return run_doctor(registry, strict=args.strict)
    if args.command == "archive-builds":
        res = archive_builds(registry, dry_run=args.dry_run, target_ids=args.targets)
        return 1 if res.get("errors") else 0
    return 1


if __name__ == "__main__":
    sys.exit(main())
