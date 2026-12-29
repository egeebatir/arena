#!/usr/bin/env python3
"""
EB Studio Unified Ecosystem Operations & Backup CLI
Zero-dependency stdlib Python 3 CLI for inspecting, auditing, snapshotting,
and backing up the 6-repo EB Studio ecosystem.
"""
import argparse
import datetime
import io
import json
import os
import re
import subprocess
import sys
import time
import zipfile

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
elif hasattr(sys.stdout, "buffer") and getattr(sys.stdout, "encoding", "").lower() != "utf-8":
    sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding="utf-8", errors="replace")

DOCS_DIR = r"c:\Users\egebatir\Documents"
FUTBOL_DIR = os.path.join(DOCS_DIR, "futbol")
DASHDOG_DIR = r"C:\Users\egebatir\Desktop\developer shit\telemonitor"
AUTO_DIR = os.path.join(DOCS_DIR, "futbol_automation")
LIVE_DIR = os.path.join(DOCS_DIR, "futbol_live")
YT_LIVE_DIR = os.path.join(DOCS_DIR, "bolgol-live-youtube")
WEB_DIR = os.path.join(DOCS_DIR, "Bol Gol Futbol", "webfutbol")
BACKUP_ROOT = os.path.join(DOCS_DIR, "BOL GOL FUTBOL YEDEK", "ecosystem_snapshots")
SNAPSHOT_PATH = os.path.join(FUTBOL_DIR, "tools", "studio_snapshot.json")

REPOS = [
    {"id": "futbol", "name": "Bol Gol Futbol", "path": FUTBOL_DIR},
    {"id": "DashDog", "name": "DashDog", "path": DASHDOG_DIR},
    {"id": "futbol_automation", "name": "Futbol Automation", "path": AUTO_DIR},
    {"id": "futbol_live", "name": "Futbol Live", "path": LIVE_DIR},
    {"id": "bolgol-live-youtube", "name": "BolGol Live YouTube", "path": YT_LIVE_DIR},
    {"id": "webfutbol", "name": "ebstudyo.com Web", "path": WEB_DIR},
]

MASTER_GOAL = {
    "deadline": "2027-02-13",
    "target_play_store_apps": 3,
    "target_downloads": 30000,
    "target_weekly_revenue_usd": 100,
    "channels": ["Google Play", "YouTube Shorts", "Instagram Reels", "TikTok", "ebstudyo.com"],
}

BINARY_BLOAT_EXTS = {".aab", ".apk", ".avi", ".mp4", ".mov", ".mkv", ".zip", ".exe", ".msi", ".idsig"}

FORBIDDEN_SECRET_PATTERNS = [
    re.compile(r"(^|/)\.env(\.[^/]+)?$", re.IGNORECASE),
    re.compile(r"\.(jks|keystore|p12|pem|key)$", re.IGNORECASE),
    re.compile(r"(service_account|client_secret|credentials|keystore\.properties)", re.IGNORECASE),
    re.compile(r"(^|/)[^/]*token[^/]*\.(json|pickle|txt)$", re.IGNORECASE),
    re.compile(r"dashdog-\d+-[a-f0-9]+\.json$", re.IGNORECASE),
]

ALLOWED_NON_SECRET_NAMES = {
    ".env.example",
    ".env.template",
    ".env.sample",
    "keystore.properties.example",
}


def _is_secret_path(rel_path: str) -> bool:
    norm = rel_path.replace("\\", "/")
    base = os.path.basename(norm).lower()
    if base in ALLOWED_NON_SECRET_NAMES:
        return False
    if base.endswith(".tokens.json") or "/design-tokens/" in f"/{norm.lower()}":
        return False
    return any(pat.search(norm) for pat in FORBIDDEN_SECRET_PATTERNS)


def _is_forbidden_backup_file(path: str) -> bool:
    ext = os.path.splitext(path)[1].lower()
    if ext in BINARY_BLOAT_EXTS or ext in {".pck", ".wasm"}:
        return True
    if _is_secret_path(path):
        return True
    lower_name = os.path.basename(path).lower()
    if any(tok in lower_name for tok in ("secret", "token", "service_account", "credential")):
        return True
    return False


def _run_git(repo_path: str, args: list) -> tuple:
    try:
        res = subprocess.run(
            ["git", "-C", repo_path] + args,
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=15,
        )
        return res.returncode == 0, res.stdout.strip(), res.stderr.strip()
    except Exception as exc:
        return False, "", str(exc)


def _detect_version(repo_id: str, repo_path: str) -> str:
    if not os.path.isdir(repo_path):
        return "missing"

    if repo_id in ("futbol", "futbol_live"):
        cfg = os.path.join(repo_path, "export_presets.cfg")
        if os.path.isfile(cfg):
            with open(cfg, "r", encoding="utf-8", errors="replace") as f:
                txt = f.read()
            c = re.search(r"version/code=(\d+)", txt)
            n = re.search(r'version/name="([^"]+)"', txt)
            if c and n:
                return f"{n.group(1)} (code {c.group(1)})"
        return "unknown"

    if repo_id == "DashDog":
        gradle = os.path.join(repo_path, "android-app", "app", "build.gradle.kts")
        latest = os.path.join(repo_path, "web-hub", "api", "v1", "companion", "latest.json")
        parts = []
        if os.path.isfile(gradle):
            with open(gradle, "r", encoding="utf-8", errors="replace") as f:
                txt = f.read()
            c = re.search(r"versionCode\s*=\s*(\d+)", txt)
            n = re.search(r'versionName\s*=\s*"([^"]+)"', txt)
            if c and n:
                parts.append(f"Android {n.group(1)} ({c.group(1)})")
        if os.path.isfile(latest):
            try:
                with open(latest, "r", encoding="utf-8") as f:
                    data = json.load(f)
                if data.get("version"):
                    parts.append(f"Bridge {data['version']}")
            except Exception:
                pass
        return " | ".join(parts) if parts else "unknown"

    if repo_id == "webfutbol":
        ver_file = os.path.join(repo_path, "api", "version.json")
        if os.path.isfile(ver_file):
            try:
                with open(ver_file, "r", encoding="utf-8") as f:
                    data = json.load(f)
                return f"{data.get('version_name', '?')} (code {data.get('version_code', '?')})"
            except Exception:
                pass
        return "unknown"

    if repo_id == "futbol_automation":
        fix_file = os.path.join(repo_path, "config", "fixtures.json")
        if os.path.isfile(fix_file):
            try:
                with open(fix_file, "r", encoding="utf-8") as f:
                    data = json.load(f)
                return f"queue v{data.get('version', '?')}"
            except Exception:
                pass
        return "unknown"

    if repo_id == "bolgol-live-youtube":
        ver_file = os.path.join(repo_path, "VERSION")
        if os.path.isfile(ver_file):
            with open(ver_file, "r", encoding="utf-8", errors="replace") as f:
                return f.read().strip() or "unknown"
        return "unknown"

    return "unknown"


def _scan_root_binary_bloat(repo_path: str) -> dict:
    if not os.path.isdir(repo_path):
        return {"count": 0, "bytes": 0, "mb": 0.0, "files": []}
    total_bytes = 0
    files = []
    try:
        for entry in os.scandir(repo_path):
            if entry.is_file():
                ext = os.path.splitext(entry.name)[1].lower()
                if ext in BINARY_BLOAT_EXTS:
                    sz = entry.stat().st_size
                    total_bytes += sz
                    files.append(entry.name)
    except OSError:
        pass
    return {
        "count": len(files),
        "bytes": total_bytes,
        "mb": round(total_bytes / (1024 * 1024), 2),
        "files": sorted(files),
    }


def _parse_iso_utc(date_str: str):
    if not date_str:
        return None
    clean = date_str.strip()
    if clean.endswith("Z"):
        clean = clean[:-1] + "+00:00"
    try:
        dt = datetime.datetime.fromisoformat(clean)
        if dt.tzinfo is None:
            dt = dt.replace(tzinfo=datetime.timezone.utc)
        return dt.astimezone(datetime.timezone.utc)
    except ValueError:
        return None


def inspect_fixtures() -> dict:
    fixtures_file = os.path.join(AUTO_DIR, "config", "fixtures.json")
    played_file = os.path.join(AUTO_DIR, "config", "played_matches.json")
    result = {
        "exists": os.path.isfile(fixtures_file),
        "queue_version": None,
        "total": 0,
        "upcoming": 0,
        "stale": 0,
        "unparseable": 0,
        "played_count": 0,
    }
    if not result["exists"]:
        return result

    now_utc = datetime.datetime.now(datetime.timezone.utc)
    try:
        with open(fixtures_file, "r", encoding="utf-8") as f:
            data = json.load(f)
        result["queue_version"] = data.get("version")
        fixtures = data.get("fixtures", [])
        result["total"] = len(fixtures)
        for item in fixtures:
            dt = _parse_iso_utc(str(item.get("date", "")))
            if dt is None:
                result["unparseable"] += 1
            elif dt >= now_utc:
                result["upcoming"] += 1
            else:
                result["stale"] += 1
    except Exception as exc:
        result["error"] = str(exc)

    if os.path.isfile(played_file):
        try:
            with open(played_file, "r", encoding="utf-8") as f:
                played = json.load(f)
            if isinstance(played, dict):
                result["played_count"] = len(played.get("played_ids", played))
            elif isinstance(played, list):
                result["played_count"] = len(played)
        except Exception:
            pass

    return result


def inspect_repo(repo_spec: dict) -> dict:
    repo_id = repo_spec["id"]
    path = repo_spec["path"]
    exists = os.path.isdir(path)
    info = {
        "id": repo_id,
        "name": repo_spec["name"],
        "path": path,
        "exists": exists,
        "is_git": False,
        "branch": "n/a",
        "dirty_count": 0,
        "untracked_count": 0,
        "version": _detect_version(repo_id, path),
        "tracked_secrets": [],
        "root_binary_bloat": _scan_root_binary_bloat(path),
    }
    if not exists:
        return info

    ok_git, branch, _ = _run_git(path, ["rev-parse", "--abbrev-ref", "HEAD"])
    if not ok_git:
        return info

    info["is_git"] = True
    info["branch"] = branch or "HEAD"

    ok_st, st_out, _ = _run_git(path, ["status", "--porcelain"])
    if ok_st and st_out:
        for line in st_out.splitlines():
            if line.startswith("??"):
                info["untracked_count"] += 1
            elif line.strip():
                info["dirty_count"] += 1

    ok_ls, ls_out, _ = _run_git(path, ["ls-files"])
    if ok_ls and ls_out:
        secrets = [rel for rel in ls_out.splitlines() if _is_secret_path(rel)]
        info["tracked_secrets"] = secrets

    return info


def collect_ecosystem_state() -> dict:
    repo_reports = [inspect_repo(r) for r in REPOS]
    fixtures = inspect_fixtures()
    warnings = []

    for r in repo_reports:
        if not r["exists"]:
            warnings.append(f"Missing repository directory: {r['id']} ({r['path']})")
        if r["tracked_secrets"]:
            warnings.append(f"Tracked secret file(s) in {r['id']}: {', '.join(r['tracked_secrets'])}")
        if r["root_binary_bloat"]["mb"] >= 50.0:
            warnings.append(
                f"Root binary bloat in {r['id']}: {r['root_binary_bloat']['mb']} MB "
                f"({r['root_binary_bloat']['count']} files)"
            )

    if fixtures.get("exists") and fixtures.get("stale", 0) > 0:
        warnings.append(
            f"Fixture queue has {fixtures['stale']} stale / past-date fixture(s) vs {fixtures['upcoming']} upcoming"
        )

    versions = {r["id"]: r["version"] for r in repo_reports}
    return {
        "generated_at_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "master_goal": MASTER_GOAL,
        "versions": versions,
        "repos": repo_reports,
        "fixtures": fixtures,
        "overall_health": "WARN" if warnings else "HEALTHY",
        "warnings": warnings,
    }


def cmd_status() -> int:
    state = collect_ecosystem_state()
    print("=" * 96)
    print(f"EB STUDIO ECOSYSTEM STATUS  |  UTC {state['generated_at_utc']}  |  Goal Deadline: {MASTER_GOAL['deadline']}")
    print("=" * 96)
    header = f"{'REPO':<20} {'BRANCH':<14} {'DIRTY':>5} {'UNTRK':>5} {'SECRETS':>7} {'BLOAT(MB)':>9}  {'VERSION'}"
    print(header)
    print("-" * 96)
    for r in state["repos"]:
        sec_label = "SAFE" if not r["tracked_secrets"] else f"LEAK({len(r['tracked_secrets'])})"
        bloat_mb = f"{r['root_binary_bloat']['mb']:.1f}"
        branch = r["branch"] if r["is_git"] else "no-git"
        print(
            f"{r['id']:<20} {branch:<14} {r['dirty_count']:>5} {r['untracked_count']:>5} "
            f"{sec_label:>7} {bloat_mb:>9}  {r['version']}"
        )

    fix = state["fixtures"]
    print("-" * 96)
    if fix["exists"]:
        print(
            f"FIXTURE QUEUE (v{fix['queue_version']}): total={fix['total']} | "
            f"upcoming={fix['upcoming']} | stale={fix['stale']} | played={fix['played_count']}"
        )
    else:
        print("FIXTURE QUEUE: fixtures.json not found")

    if state["warnings"]:
        print("\nWARNINGS:")
        for w in state["warnings"]:
            print(f"  [!] {w}")
    else:
        print("\nHEALTH: ALL 6 REPOS CLEAN & SAFE")
    print("=" * 96)
    return 0


def cmd_audit() -> int:
    suites = [
        ("futbol/test_backend_logic", FUTBOL_DIR, os.path.join(FUTBOL_DIR, "tests", "test_backend_logic.py")),
        ("futbol/test_version_integrity", FUTBOL_DIR, os.path.join(FUTBOL_DIR, "tests", "test_version_integrity.py")),
        ("futbol/test_ecosystem_health", FUTBOL_DIR, os.path.join(FUTBOL_DIR, "tests", "test_ecosystem_health.py")),
        ("futbol/test_aso_listings", FUTBOL_DIR, os.path.join(FUTBOL_DIR, "tests", "test_aso_listings.py")),
        ("futbol/test_play_console_growth", FUTBOL_DIR, os.path.join(FUTBOL_DIR, "tests", "test_play_console_growth.py")),
        ("automation/test_dynamic_metadata", AUTO_DIR, os.path.join(AUTO_DIR, "tests", "test_dynamic_metadata.py")),
    ]

    results = []
    print("=" * 84)
    print("EB STUDIO UNIFIED TEST AUDIT")
    print("=" * 84)
    print(f"{'SUITE':<36} {'STATUS':<10} {'TIME':>7}  {'NOTE'}")
    print("-" * 84)

    all_passed = True
    for label, cwd, script_path in suites:
        if not os.path.isfile(script_path):
            results.append((label, "SKIP", 0.0, "file not found"))
            print(f"{label:<36} {'SKIP':<10} {'0.0s':>7}  file not found")
            continue
        t0 = time.monotonic()
        res = subprocess.run(
            [sys.executable, script_path],
            cwd=cwd,
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=120,
        )
        elapsed = time.monotonic() - t0
        if res.returncode == 0:
            status = "PASS"
            note = "ok"
        else:
            status = "FAIL"
            all_passed = False
            tail_lines = [ln.strip() for ln in (res.stdout + "\n" + res.stderr).splitlines() if ln.strip()]
            note = tail_lines[-1][:60] if tail_lines else f"exit={res.returncode}"
        results.append((label, status, elapsed, note))
        print(f"{label:<36} {status:<10} {elapsed:>6.1f}s  {note}")

    passed = sum(1 for _, s, _, _ in results if s == "PASS")
    failed = sum(1 for _, s, _, _ in results if s == "FAIL")
    # Domain & Indexing Hygiene Check (robots.txt + sitemap.xml presence)
    robots_p = os.path.join(WEB_DIR, "robots.txt")
    sitemap_p = os.path.join(WEB_DIR, "sitemap.xml")
    dom_ok = os.path.isfile(robots_p) and os.path.isfile(sitemap_p)
    if dom_ok:
        try:
            r_txt = open(robots_p, encoding="utf-8", errors="ignore").read()
            dom_ok = "sitemap.xml" in r_txt.lower()
        except OSError:
            dom_ok = False
    dom_status = "PASS" if dom_ok else "FAIL"
    if not dom_ok:
        all_passed = False
        failed += 1
    else:
        passed += 1
    print(f"{'web/domain_indexing_hygiene':<36} {dom_status:<10} {'0.0s':>7}  robots.txt + sitemap.xml")
    print("-" * 84)
    print(f"SUMMARY: {passed} PASS / {failed} FAIL / {len(results) + 1} TOTAL")
    print("=" * 84)
    return 0 if all_passed else 1


def cmd_snapshot() -> int:
    state = collect_ecosystem_state()
    os.makedirs(os.path.dirname(SNAPSHOT_PATH), exist_ok=True)
    with open(SNAPSHOT_PATH, "w", encoding="utf-8") as f:
        json.dump(state, f, indent=2, ensure_ascii=False)
        f.write("\n")
    print(f"[Snapshot] Saved telemetry snapshot -> {SNAPSHOT_PATH}")
    print(
        f"[Snapshot] Health={state['overall_health']} | Warnings={len(state['warnings'])} | "
        f"Goal={MASTER_GOAL['target_play_store_apps']} apps / {MASTER_GOAL['target_downloads']} downloads / "
        f"${MASTER_GOAL['target_weekly_revenue_usd']}/wk by {MASTER_GOAL['deadline']}"
    )
    return 0


def cmd_backup() -> int:
    os.makedirs(BACKUP_ROOT, exist_ok=True)
    ts = datetime.datetime.now().strftime("%Y%m%d_%H%M%S")
    zip_path = os.path.join(BACKUP_ROOT, f"eb_studio_snapshot_{ts}.zip")

    candidates = [
        ("root/COUNCIL_BOARD.md", os.path.join(DOCS_DIR, "COUNCIL_BOARD.md")),
        ("futbol/COUNCIL_BOARD.md", os.path.join(FUTBOL_DIR, "COUNCIL_BOARD.md")),
        ("futbol/GEMINI.md", os.path.join(FUTBOL_DIR, "GEMINI.md")),
        ("futbol/config/ecosystem_registry.json", os.path.join(FUTBOL_DIR, "config", "ecosystem_registry.json")),
        ("futbol/export_presets.cfg", os.path.join(FUTBOL_DIR, "export_presets.cfg")),
        ("futbol/store_assets/aso_listings.json", os.path.join(FUTBOL_DIR, "store_assets", "aso_listings.json")),
        ("futbol/tools/studio_snapshot.json", SNAPSHOT_PATH),
        ("futbol_automation/config/fixtures.json", os.path.join(AUTO_DIR, "config", "fixtures.json")),
        ("futbol_automation/config/played_matches.json", os.path.join(AUTO_DIR, "config", "played_matches.json")),
        ("futbol_automation/config/star_players.json", os.path.join(AUTO_DIR, "config", "star_players.json")),
        ("dashdog/android-app/app/build.gradle.kts", os.path.join(DASHDOG_DIR, "android-app", "app", "build.gradle.kts")),
        ("dashdog/web-hub/api/v1/companion/latest.json", os.path.join(DASHDOG_DIR, "web-hub", "api", "v1", "companion", "latest.json")),
        ("dashdog/version_manifest.json", os.path.join(DASHDOG_DIR, "version_manifest.json")),
        ("webfutbol/api/version.json", os.path.join(WEB_DIR, "api", "version.json")),
    ]

    included = []
    skipped = []
    with zipfile.ZipFile(zip_path, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as zf:
        for arcname, src in candidates:
            if not os.path.isfile(src):
                skipped.append((arcname, "missing"))
                continue
            if _is_forbidden_backup_file(src):
                skipped.append((arcname, "blocked_by_safety_filter"))
                continue
            zf.write(src, arcname=arcname)
            included.append((arcname, os.path.getsize(src)))

    zip_kb = os.path.getsize(zip_path) / 1024.0
    print(f"[Backup] Created safe ecosystem snapshot: {zip_path} ({zip_kb:.1f} KB)")
    print(f"[Backup] Included {len(included)} config/board files (0 secrets, 0 binaries):")
    for arcname, sz in included:
        print(f"  + {arcname} ({sz:,} bytes)")
    if skipped:
        print("[Backup] Skipped:")
        for arcname, reason in skipped:
            print(f"  - {arcname} ({reason})")
    return 0


def main() -> int:
    if len(sys.argv) >= 2 and sys.argv[1] == "autopilot":
        tools_dir = os.path.dirname(os.path.abspath(__file__))
        if tools_dir not in sys.path:
            sys.path.insert(0, tools_dir)
        import eb_autopilot
        return eb_autopilot.main(sys.argv[2:])

    if len(sys.argv) >= 2 and sys.argv[1] == "insights":
        tools_dir = os.path.dirname(os.path.abspath(__file__))
        if tools_dir not in sys.path:
            sys.path.insert(0, tools_dir)
        import eb_google_insights
        return eb_google_insights.main(sys.argv[2:])

    if len(sys.argv) >= 2 and sys.argv[1] == "play-audit":
        tools_dir = os.path.dirname(os.path.abspath(__file__))
        if tools_dir not in sys.path:
            sys.path.insert(0, tools_dir)
        import play_console_audit
        play_console_audit.main()
        return 0

    delegated_cmds = {"release", "doctor", "archive-builds"}
    if len(sys.argv) >= 2 and sys.argv[1] in delegated_cmds:
        tools_dir = os.path.dirname(os.path.abspath(__file__))
        if tools_dir not in sys.path:
            sys.path.insert(0, tools_dir)
        sys.modules.setdefault("eb_studio", sys.modules[__name__])
        import eb_release
        return eb_release.main(sys.argv[1:])

    parser = argparse.ArgumentParser(
        prog="eb_studio",
        description="EB Studio Unified Ecosystem Operations, Release & Backup CLI",
    )
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("status", help="Inspect git, versions, secret hygiene, fixtures, and binary bloat across all 6 repos")
    sub.add_parser("audit", help="Run unified test suites across futbol and futbol_automation")
    sub.add_parser("snapshot", help="Generate tools/studio_snapshot.json telemetry snapshot")
    sub.add_parser("backup", help="Create a safe secret-free & binary-free zip backup in BOL GOL FUTBOL YEDEK")
    sub.add_parser("release", help="Run unified 8-stage release & propagation pipeline for any registered app")
    sub.add_parser("doctor", help="Audit end-to-end version drift, web links, secrets, archives, and tasks")
    sub.add_parser("archive-builds", help="Safely archive compiled .aab/.apk/.idsig builds with SHA-256 manifest")
    sub.add_parser("autopilot", help="Run zero-token 100% ecosystem audit and emit 5-section AUTOPILOT_REPORT.md")
    sub.add_parser("insights", help="Sync read-only GA4, AdSense, AdMob, and Search Console insights")
    sub.add_parser("play-audit", help="Run zero-token live Google Play Console visibility, IAP, reviews & Vitals audit")

    args = parser.parse_args()
    if args.command == "status":
        return cmd_status()
    if args.command == "audit":
        return cmd_audit()
    if args.command == "snapshot":
        return cmd_snapshot()
    if args.command == "backup":
        return cmd_backup()
    return 1


if __name__ == "__main__":
    sys.exit(main())
