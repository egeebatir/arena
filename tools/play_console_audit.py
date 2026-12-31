"""
EB Stüdyo Zero-Token Google Play Console Visibility & Health Auditor
Audits live Google Play Console state via androidpublisher v3 + playdeveloperreporting v1beta1
for both com.ebstudyo.bolgol and com.ebstudyo.dashdog:
  - Store listings locale coverage, character utilization, promo video presence
  - Image slot completeness (icon, featureGraphic, phoneScreenshots, 7in & 10in tablet screenshots)
  - One-Time Product (IAP) localization & active offers coverage
  - Unreplied user reviews
  - Android Vitals freshness & error issues
  - Writes output/PLAY_CONSOLE_AUDIT.json and output/PLAY_CONSOLE_AUDIT.md

Usage:
    python tools/play_console_audit.py
"""
from __future__ import annotations

import datetime
import io
import json
import os
import sys

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
elif hasattr(sys.stdout, "buffer"):
    sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding="utf-8", errors="replace")

from google.oauth2 import service_account
from googleapiclient.discovery import build

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KEY_PATH = os.path.join(ROOT, "tools", "service_account.json")
OUT_JSON = os.path.join(ROOT, "output", "PLAY_CONSOLE_AUDIT.json")
OUT_MD = os.path.join(ROOT, "output", "PLAY_CONSOLE_AUDIT.md")

PACKAGES = ["com.ebstudyo.bolgol", "com.ebstudyo.dashdog"]


def audit_package(pub_svc, rep_svc, pkg: str) -> dict:
    res = {
        "package": pkg,
        "details": {},
        "tracks": [],
        "listings": [],
        "iaps": [],
        "reviews_total": 0,
        "reviews_unreplied": 0,
        "vitals_errors": [],
        "gaps": [],
    }
    edit = pub_svc.edits().insert(packageName=pkg, body={}).execute()
    eid = edit["id"]
    try:
        res["details"] = pub_svc.edits().details().get(packageName=pkg, editId=eid).execute()
        tracks = pub_svc.edits().tracks().list(packageName=pkg, editId=eid).execute().get("tracks", [])
        for t in tracks:
            rels = t.get("releases", [])
            if rels:
                r0 = rels[0]
                res["tracks"].append({
                    "track": t.get("track"),
                    "name": r0.get("name", ""),
                    "versionCodes": r0.get("versionCodes", []),
                    "status": r0.get("status", ""),
                })

        expected_videos = {}
        aso_path = os.path.join(ROOT, "store_assets", "aso_listings.json")
        if pkg == "com.ebstudyo.bolgol" and os.path.isfile(aso_path):
            try:
                with open(aso_path, "r", encoding="utf-8") as af:
                    aso_cfg = json.load(af)
                expected_videos = {
                    k: str(v).strip()
                    for k, v in (aso_cfg.get("promo_video_urls") or {}).items()
                    if k != "default" and str(v).strip()
                }
            except Exception:
                expected_videos = {}

        listings = pub_svc.edits().listings().list(packageName=pkg, editId=eid).execute().get("listings", [])
        missing_video = 0
        mismatched_videos = []
        missing_tablet = 0
        short_full = 0
        for l in listings:
            lang = l["language"]
            imgs = {}
            for itype in ("icon", "featureGraphic", "phoneScreenshots", "sevenInchScreenshots", "tenInchScreenshots"):
                try:
                    imgs[itype] = len(
                        pub_svc.edits().images().list(packageName=pkg, editId=eid, language=lang, imageType=itype).execute().get("images", [])
                    )
                except Exception:
                    imgs[itype] = -1
            vid = l.get("video", "")
            full_len = len(l.get("fullDescription", ""))
            if expected_videos:
                exp_vid = expected_videos.get(lang, "")
                if vid != exp_vid:
                    mismatched_videos.append(f"{lang} (live={vid or 'NONE'}, expected={exp_vid or 'NONE'})")
            elif not vid:
                missing_video += 1
            if imgs.get("sevenInchScreenshots", 0) < 3 or imgs.get("tenInchScreenshots", 0) < 3:
                missing_tablet += 1
            if full_len < 1500:
                short_full += 1
            res["listings"].append({
                "language": lang,
                "title": l.get("title", ""),
                "title_len": len(l.get("title", "")),
                "short_len": len(l.get("shortDescription", "")),
                "full_len": full_len,
                "video": vid,
                "images": imgs,
            })

        if expected_videos:
            if mismatched_videos:
                res["gaps"].append(f"Promo video locale mismatch ({len(mismatched_videos)}): " + "; ".join(mismatched_videos[:5]))
        elif missing_video:
            res["gaps"].append(f"{missing_video}/{len(listings)} locales missing Promo Video URL")
        if missing_tablet:
            res["gaps"].append(f"{missing_tablet}/{len(listings)} locales missing 7in/10in tablet landscape screenshots")
        if short_full:
            res["gaps"].append(f"{short_full}/{len(listings)} locales have underutilized fullDescription (<1500/4000 chars)")
    finally:
        try:
            pub_svc.edits().delete(packageName=pkg, editId=eid).execute()
        except Exception:
            pass

    # One-time products (IAP)
    try:
        prods = pub_svc.monetization().onetimeproducts().list(packageName=pkg).execute().get("oneTimeProducts", [])
        locale_count = len(res["listings"])
        for p in prods:
            pid = p.get("productId", "")
            plangs = [x.get("languageCode") for x in p.get("listings", [])]
            offers_cnt = 0
            for opt in p.get("purchaseOptions", []):
                try:
                    o = pub_svc.monetization().onetimeproducts().purchaseOptions().offers().list(
                        packageName=pkg, productId=pid, purchaseOptionId=opt.get("purchaseOptionId", "")
                    ).execute()
                    offers_cnt += len(o.get("oneTimeProductOffers", []))
                except Exception:
                    pass
            res["iaps"].append({
                "productId": pid,
                "localized_count": len(plangs),
                "languages": plangs,
                "offers_count": offers_cnt,
            })
            if len(plangs) < locale_count:
                res["gaps"].append(f"IAP '{pid}' only localized in {len(plangs)}/{locale_count} store locales")
            if offers_cnt == 0:
                res["gaps"].append(f"IAP '{pid}' has 0 promotional offers configured")
    except Exception as e:
        res["iap_error"] = str(e)[:200]

    # Reviews
    try:
        revs = pub_svc.reviews().list(packageName=pkg, maxResults=50).execute().get("reviews", [])
        res["reviews_total"] = len(revs)
        unrep = [r for r in revs if not any("developerComment" in c for c in r.get("comments", []))]
        res["reviews_unreplied"] = len(unrep)
        if unrep:
            res["gaps"].append(f"{len(unrep)} user review(s) awaiting developer reply")
    except Exception as e:
        res["reviews_error"] = str(e)[:200]

    # Vitals Error Issues
    try:
        issues = rep_svc.vitals().errors().issues().search(parent=f"apps/{pkg}", pageSize=10).execute().get("errorIssues", [])
        res["vitals_errors"] = [
            {"type": i.get("type"), "cause": i.get("cause"), "events": i.get("errorReportCount")}
            for i in issues
        ]
    except Exception as e:
        res["vitals_error"] = str(e)[:200]

    return res


def render_md(report: dict) -> str:
    lines = [
        "# Google Play Console Live Visibility & Health Audit",
        f"- Generated (UTC): {report['generated_at_utc']}",
        "",
    ]
    for pkg, info in report["apps"].items():
        lines.append(f"## `{pkg}`")
        lines.append(f"- Default Language: `{info['details'].get('defaultLanguage', '?')}` | Website: `{info['details'].get('contactWebsite', '')}`")
        lines.append(f"- Store Locales Live: **{len(info['listings'])}**")
        with_vid = sum(1 for l in info["listings"] if l["video"])
        with_tab = sum(1 for l in info["listings"] if l["images"].get("tenInchScreenshots", 0) >= 3)
        lines.append(f"- Promo Video Coverage: **{with_vid}/{len(info['listings'])}** | Tablet 16:9 Coverage: **{with_tab}/{len(info['listings'])}**")
        lines.append(f"- User Reviews (recent): **{info['reviews_total']}** (Unreplied: **{info['reviews_unreplied']}**)")
        lines.append(f"- Active Tracks: " + ", ".join(f"`{t['track']}={t['name']}({t['status']})`" for t in info["tracks"]))
        if info["iaps"]:
            lines.append("- In-App Products: " + ", ".join(f"`{i['productId']}` ({i['localized_count']} locales, {i['offers_count']} offers)" for i in info["iaps"]))
        if info["gaps"]:
            lines.append("- **Detected Gaps:**")
            for g in info["gaps"]:
                lines.append(f"  - {g}")
        else:
            lines.append("- **Detected Gaps:** None (100% Green!)")
        lines.append("")
    return "\n".join(lines)


def main():
    creds_pub = service_account.Credentials.from_service_account_file(
        KEY_PATH, scopes=["https://www.googleapis.com/auth/androidpublisher"]
    )
    creds_rep = service_account.Credentials.from_service_account_file(
        KEY_PATH, scopes=["https://www.googleapis.com/auth/playdeveloperreporting"]
    )
    pub_svc = build("androidpublisher", "v3", credentials=creds_pub, cache_discovery=False)
    rep_svc = build("playdeveloperreporting", "v1beta1", credentials=creds_rep, cache_discovery=False)

    report = {
        "generated_at_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "apps": {},
    }
    for pkg in PACKAGES:
        print(f"[Audit] Querying live Google Play Console state for {pkg}...")
        report["apps"][pkg] = audit_package(pub_svc, rep_svc, pkg)

    os.makedirs(os.path.dirname(OUT_JSON), exist_ok=True)
    with open(OUT_JSON, "w", encoding="utf-8") as f:
        json.dump(report, f, indent=2, ensure_ascii=False)
    md = render_md(report)
    with open(OUT_MD, "w", encoding="utf-8") as f:
        f.write(md)
    print(md)


if __name__ == "__main__":
    main()
