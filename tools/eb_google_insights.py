#!/usr/bin/env python3
"""
EB Studio Read-Only Google Insights Sync Tool
Pulls GA4, AdSense, AdMob, and Search Console metrics using strictly read-only
OAuth scopes and writes GOOGLE_INSIGHTS_REPORT.json / .md in futbol/output/.

Usage:
  python tools/eb_google_insights.py --auth          # One-time browser OAuth + sync
  python tools/eb_google_insights.py --sync          # Headless refresh using saved token
  python tools/eb_google_insights.py --days 28       # Custom lookback window (default 28)
"""
from __future__ import annotations

import argparse
import datetime
import io
import json
import os
import sys
from typing import Any, Dict, List, Optional

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
elif hasattr(sys.stdout, "buffer") and getattr(sys.stdout, "encoding", "").lower() != "utf-8":
    sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding="utf-8", errors="replace")

from google.auth.transport.requests import Request
from google.oauth2.credentials import Credentials
from google_auth_oauthlib.flow import InstalledAppFlow
from googleapiclient.discovery import build
from googleapiclient.errors import HttpError

DOCS_DIR = r"c:\Users\egebatir\Documents"
FUTBOL_DIR = os.path.join(DOCS_DIR, "futbol")
AUTO_DIR = os.path.join(DOCS_DIR, "futbol_automation")
OUTPUT_DIR = os.path.join(FUTBOL_DIR, "output")

CLIENT_SECRETS_PATH = os.path.join(AUTO_DIR, "config", "client_secrets.json")
TOKEN_PATH = os.path.join(AUTO_DIR, "config", "google_insights_token.json")
REPORT_JSON_PATH = os.path.join(OUTPUT_DIR, "GOOGLE_INSIGHTS_REPORT.json")
REPORT_MD_PATH = os.path.join(OUTPUT_DIR, "GOOGLE_INSIGHTS_REPORT.md")

DEFAULT_GA4_PROPERTY_ID = "528474395"
DEFAULT_SEARCH_CONSOLE_SITE = "https://www.ebstudyo.com/"

READONLY_SCOPES = [
    "https://www.googleapis.com/auth/analytics.readonly",
    "https://www.googleapis.com/auth/adsense.readonly",
    "https://www.googleapis.com/auth/admob.readonly",
    "https://www.googleapis.com/auth/webmasters.readonly",
]


def _extract_http_error(exc: Exception) -> str:
    if isinstance(exc, HttpError):
        status = getattr(exc.resp, "status", "?")
        detail = ""
        try:
            payload = json.loads(exc.content.decode("utf-8", errors="replace"))
            detail = payload.get("error", {}).get("message", "")
        except Exception:
            detail = str(exc)
        return f"HTTP {status}: {detail[:240]}"
    return str(exc)[:240]


def _save_credentials(creds: Credentials) -> None:
    os.makedirs(os.path.dirname(TOKEN_PATH), exist_ok=True)
    with open(TOKEN_PATH, "w", encoding="utf-8") as f:
        f.write(creds.to_json())


def get_credentials(force_auth: bool = False, scopes: Optional[List[str]] = None) -> Credentials:
    target_scopes = scopes or READONLY_SCOPES
    creds: Optional[Credentials] = None

    if not force_auth and os.path.isfile(TOKEN_PATH):
        creds = Credentials.from_authorized_user_file(TOKEN_PATH, target_scopes)

    if creds and creds.valid:
        return creds

    if creds and creds.expired and creds.refresh_token and not force_auth:
        creds.refresh(Request())
        _save_credentials(creds)
        return creds

    if not os.path.isfile(CLIENT_SECRETS_PATH):
        raise FileNotFoundError(f"OAuth client secrets not found: {CLIENT_SECRETS_PATH}")

    print("[Auth] Opening browser for read-only Google OAuth consent.")
    print("[Auth] Select the account that owns GA4/AdSense/AdMob (authuser=1 / studyoeb@gmail.com).")
    flow = InstalledAppFlow.from_client_secrets_file(CLIENT_SECRETS_PATH, target_scopes)
    creds = flow.run_local_server(
        port=0,
        open_browser=True,
        access_type="offline",
        prompt="consent",
    )
    _save_credentials(creds)
    print(f"[Auth] Saved read-only token to {TOKEN_PATH} (gitignored).")
    return creds


def _ga4_rows(resp: Dict[str, Any]) -> List[Dict[str, Any]]:
    dim_headers = [h.get("name", "") for h in resp.get("dimensionHeaders", [])]
    met_headers = [h.get("name", "") for h in resp.get("metricHeaders", [])]
    out: List[Dict[str, Any]] = []
    for row in resp.get("rows", []):
        item: Dict[str, Any] = {}
        for i, h in enumerate(dim_headers):
            item[h] = row.get("dimensionValues", [])[i].get("value", "")
        for i, h in enumerate(met_headers):
            val = row.get("metricValues", [])[i].get("value", "0")
            try:
                item[h] = int(val) if val.isdigit() else round(float(val), 4)
            except Exception:
                item[h] = val
        out.append(item)
    return out


def fetch_ga4(creds: Credentials, property_id: str, days: int) -> Dict[str, Any]:
    result: Dict[str, Any] = {"status": "error", "property_id": property_id}
    try:
        svc = build("analyticsdata", "v1beta", credentials=creds, cache_discovery=False)
        prop = f"properties/{property_id}"

        def run(body: Dict[str, Any]) -> List[Dict[str, Any]]:
            resp = svc.properties().runReport(property=prop, body=body).execute()
            return _ga4_rows(resp)

        summary_28 = run({
            "dateRanges": [{"startDate": f"{days}daysAgo", "endDate": "today"}],
            "metrics": [
                {"name": "activeUsers"},
                {"name": "newUsers"},
                {"name": "sessions"},
                {"name": "engagedSessions"},
                {"name": "engagementRate"},
                {"name": "screenPageViews"},
                {"name": "averageSessionDuration"},
            ],
        })
        summary_7 = run({
            "dateRanges": [{"startDate": "7daysAgo", "endDate": "today"}],
            "metrics": [
                {"name": "activeUsers"},
                {"name": "newUsers"},
                {"name": "sessions"},
                {"name": "screenPageViews"},
            ],
        })
        top_pages = run({
            "dateRanges": [{"startDate": f"{days}daysAgo", "endDate": "today"}],
            "dimensions": [{"name": "pagePath"}],
            "metrics": [
                {"name": "screenPageViews"},
                {"name": "activeUsers"},
                {"name": "engagedSessions"},
                {"name": "averageSessionDuration"},
            ],
            "orderBys": [{"metric": {"metricName": "screenPageViews"}, "desc": True}],
            "limit": 15,
        })
        play_by_page_rows = run({
            "dateRanges": [{"startDate": f"{days}daysAgo", "endDate": "today"}],
            "dimensions": [{"name": "pagePath"}],
            "metrics": [{"name": "eventCount"}, {"name": "totalUsers"}],
            "dimensionFilter": {
                "filter": {
                    "fieldName": "eventName",
                    "stringFilter": {"matchType": "EXACT", "value": "click_google_play"},
                }
            },
            "limit": 30,
        })
        play_by_page_map = {
            str(r.get("pagePath", "")): {
                "clicks": int(r.get("eventCount", 0)),
                "users": int(r.get("totalUsers", 0)),
            }
            for r in play_by_page_rows
        }
        for p in top_pages:
            pp = str(p.get("pagePath", ""))
            hit = play_by_page_map.get(pp, {"clicks": 0, "users": 0})
            p["play_store_clicks"] = hit["clicks"]
            p["play_store_users"] = hit["users"]
        top_sources = run({
            "dateRanges": [{"startDate": f"{days}daysAgo", "endDate": "today"}],
            "dimensions": [{"name": "sessionSourceMedium"}],
            "metrics": [{"name": "sessions"}, {"name": "activeUsers"}, {"name": "engagedSessions"}],
            "orderBys": [{"metric": {"metricName": "sessions"}, "desc": True}],
            "limit": 12,
        })
        top_countries = run({
            "dateRanges": [{"startDate": f"{days}daysAgo", "endDate": "today"}],
            "dimensions": [{"name": "country"}],
            "metrics": [{"name": "activeUsers"}, {"name": "sessions"}],
            "orderBys": [{"metric": {"metricName": "activeUsers"}, "desc": True}],
            "limit": 10,
        })
        top_events = run({
            "dateRanges": [{"startDate": f"{days}daysAgo", "endDate": "today"}],
            "dimensions": [{"name": "eventName"}],
            "metrics": [{"name": "eventCount"}, {"name": "totalUsers"}],
            "orderBys": [{"metric": {"metricName": "eventCount"}, "desc": True}],
            "limit": 15,
        })
        geo_device_rows = run({
            "dateRanges": [{"startDate": f"{days}daysAgo", "endDate": "today"}],
            "dimensions": [
                {"name": "sessionSourceMedium"},
                {"name": "country"},
                {"name": "deviceCategory"},
            ],
            "metrics": [
                {"name": "sessions"},
                {"name": "activeUsers"},
                {"name": "engagedSessions"},
                {"name": "averageSessionDuration"},
            ],
            "orderBys": [{"metric": {"metricName": "sessions"}, "desc": True}],
            "limit": 100,
        })

        def _empty_bucket() -> Dict[str, Any]:
            return {
                "sessions": 0,
                "activeUsers": 0,
                "engagedSessions": 0,
                "_dur_weighted_sum": 0.0,
                "engagement_rate_pct": 0.0,
                "weighted_avg_duration_sec": 0.0,
            }

        buckets: Dict[str, Dict[str, Any]] = {
            "clean_human": _empty_bucket(),
            "owner_internal_estimate": _empty_bucket(),
            "automation_or_qa": _empty_bucket(),
            "zero_sec_bots": _empty_bucket(),
        }
        clean_channels: List[Dict[str, Any]] = []

        for row in geo_device_rows:
            sm = str(row.get("sessionSourceMedium", ""))
            sm_low = sm.lower()
            country = str(row.get("country", ""))
            device = str(row.get("deviceCategory", "")).lower()
            sessions = int(row.get("sessions", 0))
            users = int(row.get("activeUsers", 0))
            engaged = int(row.get("engagedSessions", 0))
            avg_dur = float(row.get("averageSessionDuration", 0.0))

            if (
                "antigravity_ai_agent" in sm_low
                or "ai_qa_check" in sm_low
                or (
                    ("youtube_shorts" in sm_low or "youtube / shorts" in sm_low)
                    and device == "desktop"
                    and engaged == 0
                    and avg_dur < 1.0
                )
            ):
                bucket_key = "automation_or_qa"
            elif sm == "(direct) / (none)" and country == "Italy" and device == "desktop":
                bucket_key = "owner_internal_estimate"
            elif engaged == 0 and avg_dur < 1.0:
                bucket_key = "zero_sec_bots"
            else:
                bucket_key = "clean_human"

            b = buckets[bucket_key]
            b["sessions"] += sessions
            b["activeUsers"] += users
            b["engagedSessions"] += engaged
            b["_dur_weighted_sum"] += avg_dur * sessions

            if bucket_key == "clean_human":
                clean_channels.append({
                    "source_medium": sm,
                    "country": country,
                    "device": device,
                    "sessions": sessions,
                    "activeUsers": users,
                    "engagedSessions": engaged,
                    "avg_sec": round(avg_dur, 1),
                })

        for b in buckets.values():
            sess = b["sessions"]
            b["engagement_rate_pct"] = round((b["engagedSessions"] / sess) * 100.0, 1) if sess > 0 else 0.0
            b["weighted_avg_duration_sec"] = round(b["_dur_weighted_sum"] / sess, 1) if sess > 0 else 0.0
            del b["_dur_weighted_sum"]

        human_filtered = {
            "buckets": buckets,
            "clean_human_channels": clean_channels,
            "rows_scanned": len(geo_device_rows),
        }

        event_map: Dict[str, Dict[str, int]] = {
            str(ev.get("eventName", "")): {
                "count": int(ev.get("eventCount", 0)),
                "users": int(ev.get("totalUsers", 0)),
            }
            for ev in top_events
        }
        tracked_events = [
            "click_google_play",
            "run_quick_sim",
            "start_web_game",
            "randomize_sim_teams",
            "click_fixture_simulate",
            "click_social_channel",
        ]
        funnel_events = {name: event_map.get(name, {"count": 0, "users": 0}) for name in tracked_events}
        clean_users = max(buckets["clean_human"]["activeUsers"], 1)
        conversion_funnel = {
            "events": funnel_events,
            "clean_human_users": buckets["clean_human"]["activeUsers"],
            "play_store_click_rate_vs_clean_human_pct": round(
                (funnel_events["click_google_play"]["users"] / clean_users) * 100.0, 1
            ),
            "quick_sim_rate_vs_clean_human_pct": round(
                (funnel_events["run_quick_sim"]["users"] / clean_users) * 100.0, 1
            ),
        }

        result.update({
            "status": "ok",
            "window_days": days,
            "summary_window": summary_28[0] if summary_28 else {},
            "summary_7d": summary_7[0] if summary_7 else {},
            "top_pages": top_pages,
            "top_sources": top_sources,
            "top_countries": top_countries,
            "top_events": top_events,
            "human_filtered": human_filtered,
            "conversion_funnel": conversion_funnel,
        })
    except Exception as exc:
        result["error"] = _extract_http_error(exc)
    return result


def fetch_adsense(creds: Credentials, days: int) -> Dict[str, Any]:
    result: Dict[str, Any] = {"status": "error"}
    try:
        svc = build("adsense", "v2", credentials=creds, cache_discovery=False)
        accts_resp = svc.accounts().list().execute()
        accounts = accts_resp.get("accounts", [])
        if not accounts:
            return {"status": "empty", "note": "No AdSense accounts returned for this Google user."}

        acct = accounts[0]
        acct_name = acct["name"]
        info: Dict[str, Any] = {
            "status": "ok",
            "account_name": acct_name,
            "display_name": acct.get("displayName", ""),
            "state": acct.get("state", "UNKNOWN"),
            "currency_code": acct.get("currencyCode", "USD"),
            "sites": [],
            "alerts": [],
            "report_window": {},
        }

        try:
            sites_resp = svc.accounts().sites().list(parent=acct_name).execute()
            info["sites"] = [
                {"domain": s.get("domain"), "state": s.get("state")}
                for s in sites_resp.get("sites", [])
            ]
        except Exception as exc:
            info["sites_error"] = _extract_http_error(exc)

        try:
            alerts_resp = svc.accounts().alerts().list(parent=acct_name).execute()
            info["alerts"] = [
                {"type": a.get("type"), "severity": a.get("severity"), "message": a.get("message")}
                for a in alerts_resp.get("alerts", [])
            ]
        except Exception as exc:
            info["alerts_error"] = _extract_http_error(exc)

        end_date = datetime.date.today()
        start_date = end_date - datetime.timedelta(days=days)
        try:
            rep = svc.accounts().reports().generate(
                account=acct_name,
                startDate_year=start_date.year,
                startDate_month=start_date.month,
                startDate_day=start_date.day,
                endDate_year=end_date.year,
                endDate_month=end_date.month,
                endDate_day=end_date.day,
                metrics=[
                    "ESTIMATED_EARNINGS",
                    "IMPRESSIONS",
                    "CLICKS",
                    "PAGE_VIEWS",
                    "PAGE_VIEWS_RPM",
                    "IMPRESSIONS_CTR",
                ],
            ).execute()
            headers = [h.get("name", "") for h in rep.get("headers", [])]
            totals = rep.get("totals", {}).get("cells", [])
            info["report_window"] = {
                headers[i]: totals[i].get("value", "0")
                for i in range(min(len(headers), len(totals)))
            }
        except Exception as exc:
            info["report_error"] = _extract_http_error(exc)

        return info
    except Exception as exc:
        result["error"] = _extract_http_error(exc)
    return result


def fetch_admob(creds: Credentials, days: int) -> Dict[str, Any]:
    result: Dict[str, Any] = {"status": "error"}
    try:
        svc = build("admob", "v1", credentials=creds, cache_discovery=False)
        accts_resp = svc.accounts().list().execute()
        accounts = accts_resp.get("account", [])
        if not accounts:
            return {"status": "empty", "note": "No AdMob accounts returned for this Google user."}

        acct = accounts[0]
        acct_name = acct["name"]
        info: Dict[str, Any] = {
            "status": "ok",
            "account_name": acct_name,
            "publisher_id": acct.get("publisherId", ""),
            "currency_code": acct.get("currencyCode", "USD"),
            "apps": [],
            "ad_units": [],
            "network_summary": {},
            "by_ad_unit": [],
        }

        try:
            apps_resp = svc.accounts().apps().list(parent=acct_name).execute()
            info["apps"] = [
                {
                    "app_id": a.get("appId"),
                    "platform": a.get("platform"),
                    "approval_state": a.get("appApprovalState"),
                    "display_name": a.get("manualAppInfo", {}).get("displayName", ""),
                }
                for a in apps_resp.get("apps", [])
            ]
        except Exception as exc:
            info["apps_error"] = _extract_http_error(exc)

        try:
            units_resp = svc.accounts().adUnits().list(parent=acct_name).execute()
            info["ad_units"] = [
                {
                    "ad_unit_id": u.get("adUnitId"),
                    "name": u.get("displayName"),
                    "format": u.get("adFormat"),
                }
                for u in units_resp.get("adUnits", [])
            ]
        except Exception as exc:
            info["ad_units_error"] = _extract_http_error(exc)

        end_date = datetime.date.today()
        start_date = end_date - datetime.timedelta(days=days)
        try:
            spec = {
                "dateRange": {
                    "startDate": {"year": start_date.year, "month": start_date.month, "day": start_date.day},
                    "endDate": {"year": end_date.year, "month": end_date.month, "day": end_date.day},
                },
                "dimensions": ["AD_UNIT", "FORMAT"],
                "metrics": [
                    "ESTIMATED_EARNINGS",
                    "IMPRESSIONS",
                    "MATCHED_REQUESTS",
                    "MATCH_RATE",
                    "CLICKS",
                    "IMPRESSION_RPM",
                ],
                "sortConditions": [{"dimension": "AD_UNIT", "order": "ASCENDING"}],
                "localizationSettings": {"currencyCode": info["currency_code"]},
            }
            resp = svc.accounts().networkReport().generate(
                parent=acct_name,
                body={"reportSpec": spec},
            ).execute()
            totals = {"estimated_earnings": 0.0, "impressions": 0, "matched_requests": 0, "clicks": 0}
            rows_out: List[Dict[str, Any]] = []
            for entry in resp:
                row = entry.get("row")
                if not row:
                    continue
                dims = row.get("dimensionValues", {})
                mets = row.get("metricValues", {})
                earnings = int(mets.get("ESTIMATED_EARNINGS", {}).get("microsValue", 0)) / 1_000_000.0
                imps = int(mets.get("IMPRESSIONS", {}).get("integerValue", 0))
                matched = int(mets.get("MATCHED_REQUESTS", {}).get("integerValue", 0))
                clicks = int(mets.get("CLICKS", {}).get("integerValue", 0))
                match_rate = float(mets.get("MATCH_RATE", {}).get("doubleValue", 0.0))
                ecpm = float(mets.get("IMPRESSION_RPM", {}).get("doubleValue", 0.0))
                totals["estimated_earnings"] += earnings
                totals["impressions"] += imps
                totals["matched_requests"] += matched
                totals["clicks"] += clicks
                rows_out.append({
                    "ad_unit": dims.get("AD_UNIT", {}).get("displayLabel", dims.get("AD_UNIT", {}).get("value", "")),
                    "format": dims.get("FORMAT", {}).get("value", ""),
                    "estimated_earnings": round(earnings, 4),
                    "impressions": imps,
                    "matched_requests": matched,
                    "match_rate": round(match_rate * 100.0, 2),
                    "clicks": clicks,
                    "ecpm": round(ecpm, 4),
                })
            totals["estimated_earnings"] = round(totals["estimated_earnings"], 4)
            info["network_summary"] = totals
            info["by_ad_unit"] = rows_out
        except Exception as exc:
            info["report_error"] = _extract_http_error(exc)

        return info
    except Exception as exc:
        result["error"] = _extract_http_error(exc)
    return result


def fetch_search_console(creds: Credentials, site_url: str, days: int) -> Dict[str, Any]:
    result: Dict[str, Any] = {"status": "error", "site_url": site_url, "site_entries": []}
    try:
        svc = build("searchconsole", "v1", credentials=creds, cache_discovery=False)
        sites_resp = svc.sites().list().execute()
        site_entries = [
            {
                "siteUrl": s.get("siteUrl", ""),
                "permissionLevel": s.get("permissionLevel", ""),
            }
            for s in sites_resp.get("siteEntry", [])
        ]
        result["site_entries"] = site_entries

        verified_entries = [
            e for e in site_entries
            if e.get("permissionLevel") not in ("siteUnverifiedUser", "")
        ]
        verified_urls = [e["siteUrl"] for e in verified_entries]

        chosen_site = ""
        for preferred in ("sc-domain:ebstudyo.com", "https://www.ebstudyo.com/", "https://ebstudyo.com/"):
            if preferred in verified_urls:
                chosen_site = preferred
                break
        if not chosen_site:
            eb_matches = [u for u in verified_urls if "ebstudyo.com" in u]
            if eb_matches:
                chosen_site = eb_matches[0]

        if not chosen_site:
            result.update({
                "status": "needs_permission",
                "error": "Grant studyoeb@gmail.com Full User access in Google Search Console for ebstudyo.com",
            })
            return result

        end_date = datetime.date.today() - datetime.timedelta(days=2)
        start_date = end_date - datetime.timedelta(days=days)

        q_resp = svc.searchanalytics().query(
            siteUrl=chosen_site,
            body={
                "startDate": start_date.isoformat(),
                "endDate": end_date.isoformat(),
                "dimensions": ["query"],
                "rowLimit": 15,
            },
        ).execute()
        p_resp = svc.searchanalytics().query(
            siteUrl=chosen_site,
            body={
                "startDate": start_date.isoformat(),
                "endDate": end_date.isoformat(),
                "dimensions": ["page"],
                "rowLimit": 15,
            },
        ).execute()

        def fmt_rows(rows: List[Dict[str, Any]], key: str) -> List[Dict[str, Any]]:
            return [
                {
                    key: r.get("keys", [""])[0],
                    "clicks": int(r.get("clicks", 0)),
                    "impressions": int(r.get("impressions", 0)),
                    "ctr_pct": round(float(r.get("ctr", 0.0)) * 100.0, 2),
                    "position": round(float(r.get("position", 0.0)), 2),
                }
                for r in rows
            ]

        result.update({
            "status": "ok",
            "site_url": chosen_site,
            "verified_sites": verified_urls,
            "start_date": start_date.isoformat(),
            "end_date": end_date.isoformat(),
            "top_queries": fmt_rows(q_resp.get("rows", []), "query"),
            "top_pages": fmt_rows(p_resp.get("rows", []), "page"),
        })
    except Exception as exc:
        result["error"] = _extract_http_error(exc)
    return result


def compute_growth_actions(report: Dict[str, Any]) -> List[str]:
    actions: List[str] = []
    ga = report.get("ga4", {})
    if ga.get("status") == "ok":
        hf = ga.get("human_filtered", {})
        buckets = hf.get("buckets", {})
        ch = buckets.get("clean_human", {})
        auto_qa = buckets.get("automation_or_qa", {})
        funnel = ga.get("conversion_funnel", {})
        play_ev = funnel.get("events", {}).get("click_google_play", {})

        if ch.get("sessions", 0) > 0:
            actions.append(
                f"Temiz insan trafigi: {ch.get('activeUsers', 0)} kullanici / {ch.get('sessions', 0)} oturum "
                f"(%{ch.get('engagement_rate_pct', 0)} etkilesim, ort {ch.get('weighted_avg_duration_sec', 0)} sn)."
            )

        if auto_qa.get("sessions", 0) > 0:
            actions.append(
                f"Otomasyon/QA kaynakli {auto_qa.get('sessions', 0)} masaustu oturum ayristirildi; "
                "Shorts aciklama linki yerine kanal bio linki ve Play Store isim aratma CTA'sina odaklan."
            )

        top_sources = ga.get("top_sources", [])
        chatgpt_rows = [r for r in top_sources if "chatgpt" in str(r.get("sessionSourceMedium", "")).lower()]
        if chatgpt_rows:
            cu = sum(int(r.get("activeUsers", 0)) for r in chatgpt_rows)
            actions.append(
                f"ChatGPT AI arama {cu} kullanici getirdi; /llms.txt, JSON-LD ve /simulasyon/ iceriklerini guncel tut."
            )

        sim_pages = [
            p for p in ga.get("top_pages", [])
            if str(p.get("pagePath", "")).startswith("/simulasyon/") and len(str(p.get("pagePath", ""))) > len("/simulasyon/")
        ]
        if sim_pages:
            top_sim = sim_pages[0]
            actions.append(
                f"En cok goruntulenen pSEO mac sayfasi {top_sim.get('pagePath')} ({top_sim.get('screenPageViews', 0)} goruntuleme); "
                "benzer derbi sayfalarina Play Store CTA guclendirmesi ekle."
            )

        if play_ev.get("users", 0) > 0:
            actions.append(
                f"Google Play tiklama donusumu: {play_ev.get('count', 0)} tiklama / {play_ev.get('users', 0)} kullanici "
                f"(temiz insan oranina gore %{funnel.get('play_store_click_rate_vs_clean_human_pct', 0)})."
            )

    ads = report.get("adsense", {})
    if ads.get("status") == "ok" and ads.get("state") == "NEEDS_ATTENTION":
        actions.append("AdSense durumu NEEDS_ATTENTION: aski kalkana kadar ad_config.json ads_enabled=false kalmali.")

    adm = report.get("admob", {})
    if adm.get("status") != "ok":
        actions.append("AdMob API erisimi askida; aski kalkinca once test cihazlarini ekle, sonra ads_enabled=true onayi al.")

    sc = report.get("search_console", {})
    if sc.get("status") == "ok":
        low_ctr = [
            q for q in sc.get("top_queries", [])
            if int(q.get("impressions", 0)) >= 20 and float(q.get("ctr_pct", 0.0)) < 3.0
        ]
        if low_ctr:
            q0 = low_ctr[0]
            actions.append(
                f"GSC dusuk CTR firsati: '{q0['query']}' ({q0['impressions']} gosterim, %{q0['ctr_pct']} CTR, sira {q0['position']})."
            )
    else:
        gsc_html = os.path.join(DOCS_DIR, "Bol Gol Futbol", "webfutbol", "google7d893f46ae5033c0.html")
        if os.path.isfile(gsc_html):
            actions.append(
                "Search Console dogrulama dosyasi (google7d893f46ae5033c0.html) yerel repoda hazir; "
                "FTP deploy onayi sonrasi Search Console'da 'Dogrula' tiklaninca organik sorgular acilacak."
            )
        else:
            actions.append("Search Console yetkisi eksik: ebstudyo.com mulkune studyoeb@gmail.com Tam kullanici olarak eklenmeli.")

    return [a.replace("—", "-") for a in actions]


def render_markdown(report: Dict[str, Any]) -> str:
    lines: List[str] = [
        "# EB Stüdyo Google Insights Report (Read-Only)",
        f"- Generated (UTC): {report['generated_at_utc']}",
        f"- Lookback Window: {report['window_days']} days",
        "",
    ]

    ga = report.get("ga4", {})
    lines.append(f"## 1. Google Analytics 4 (`properties/{ga.get('property_id', '')}`)")
    if ga.get("status") == "ok":
        sw = ga.get("summary_window", {})
        s7 = ga.get("summary_7d", {})
        lines.append(
            f"- **Last 7d:** {s7.get('activeUsers', 0)} active users | "
            f"{s7.get('newUsers', 0)} new | {s7.get('sessions', 0)} sessions | "
            f"{s7.get('screenPageViews', 0)} pageviews"
        )
        lines.append(
            f"- **Last {report['window_days']}d:** {sw.get('activeUsers', 0)} active users | "
            f"{sw.get('newUsers', 0)} new | {sw.get('sessions', 0)} sessions | "
            f"{sw.get('screenPageViews', 0)} pageviews | "
            f"engagementRate={round(float(sw.get('engagementRate', 0)) * 100, 1)}% | "
            f"avgSession={round(float(sw.get('averageSessionDuration', 0)), 1)}s"
        )

        hf = ga.get("human_filtered", {})
        buckets = hf.get("buckets", {})
        if buckets:
            lines.append("")
            lines.append("### Clean Human Traffic vs Internal/Bot Breakdown")
            lines.append("| Segment | Sessions | Users | Engaged | Eng Rate % | Avg Dur (s) |")
            lines.append("| :--- | ---: | ---: | ---: | ---: | ---: |")
            for key, label in [
                ("clean_human", "Clean Human"),
                ("owner_internal_estimate", "Owner/Internal (IT Direct Desktop)"),
                ("automation_or_qa", "Automation / QA"),
                ("zero_sec_bots", "Zero-Sec Bots"),
            ]:
                b = buckets.get(key, {})
                lines.append(
                    f"| {label} | {b.get('sessions', 0)} | {b.get('activeUsers', 0)} | "
                    f"{b.get('engagedSessions', 0)} | {b.get('engagement_rate_pct', 0)} | "
                    f"{b.get('weighted_avg_duration_sec', 0)} |"
                )
            clean_chs = hf.get("clean_human_channels", [])
            if clean_chs:
                lines.append("")
                lines.append("#### Top Clean Human Channels")
                lines.append("| Source / Medium | Country | Device | Sessions | Users | Engaged | Avg (s) |")
                lines.append("| :--- | :--- | :--- | ---: | ---: | ---: | ---: |")
                for c in clean_chs[:12]:
                    lines.append(
                        f"| `{c['source_medium']}` | {c['country']} | {c['device']} | "
                        f"{c['sessions']} | {c['activeUsers']} | {c['engagedSessions']} | {c['avg_sec']} |"
                    )

        cf = ga.get("conversion_funnel", {})
        if cf.get("events"):
            lines.append("")
            lines.append("### Conversion Funnel")
            lines.append(
                f"- **Play Store Click Rate (vs Clean Human Users):** "
                f"{cf.get('play_store_click_rate_vs_clean_human_pct', 0)}% | "
                f"**Quick Sim Rate:** {cf.get('quick_sim_rate_vs_clean_human_pct', 0)}%"
            )
            lines.append("| Event | Count | Users |")
            lines.append("| :--- | ---: | ---: |")
            for ev_name, ev_vals in cf["events"].items():
                lines.append(f"| `{ev_name}` | {ev_vals.get('count', 0)} | {ev_vals.get('users', 0)} |")

        if ga.get("top_sources"):
            lines.append("")
            lines.append("### Top Traffic Sources (Raw)")
            lines.append("| Source / Medium | Sessions | Users | Engaged |")
            lines.append("| :--- | ---: | ---: | ---: |")
            for r in ga["top_sources"][:10]:
                lines.append(
                    f"| `{r.get('sessionSourceMedium', '')}` | {r.get('sessions', 0)} | "
                    f"{r.get('activeUsers', 0)} | {r.get('engagedSessions', 0)} |"
                )
        if ga.get("top_pages"):
            lines.append("")
            lines.append("### Top Pages & Play Store Funnel")
            lines.append("| Page | Views | Users | Engaged | Avg (s) | Play Clicks |")
            lines.append("| :--- | ---: | ---: | ---: | ---: | ---: |")
            for r in ga["top_pages"][:12]:
                lines.append(
                    f"| `{r.get('pagePath', '')}` | {r.get('screenPageViews', 0)} | "
                    f"{r.get('activeUsers', 0)} | {r.get('engagedSessions', 0)} | "
                    f"{round(float(r.get('averageSessionDuration', 0)), 1)} | "
                    f"{r.get('play_store_clicks', 0)} ({r.get('play_store_users', 0)}u) |"
                )
        if ga.get("top_events"):
            lines.append("")
            lines.append("### Top Events")
            lines.append("| Event | Count | Users |")
            lines.append("| :--- | ---: | ---: |")
            for r in ga["top_events"][:10]:
                lines.append(
                    f"| `{r.get('eventName', '')}` | {r.get('eventCount', 0)} | {r.get('totalUsers', 0)} |"
                )
    else:
        lines.append(f"- Status: `{ga.get('status')}` ({ga.get('error', 'unknown')})")

    lines.append("")
    ads = report.get("adsense", {})
    lines.append("## 2. Google AdSense")
    if ads.get("status") == "ok":
        rw = ads.get("report_window", {})
        lines.append(f"- Account: `{ads.get('account_name')}` | State: **{ads.get('state')}** | Currency: `{ads.get('currency_code')}`")
        if rw:
            lines.append(
                f"- **Last {report['window_days']}d:** Earnings={rw.get('ESTIMATED_EARNINGS', '0')} | "
                f"Impressions={rw.get('IMPRESSIONS', '0')} | Clicks={rw.get('CLICKS', '0')} | "
                f"RPM={rw.get('PAGE_VIEWS_RPM', '0')}"
            )
        elif ads.get("report_error"):
            lines.append(f"- Report note: {ads['report_error']}")
        if ads.get("alerts"):
            lines.append("- Active Alerts:")
            for a in ads["alerts"]:
                lines.append(f"  - [{a.get('severity')}] {a.get('type')}: {a.get('message')}")
    else:
        lines.append(f"- Status: `{ads.get('status')}` ({ads.get('error', ads.get('note', 'unknown'))})")

    lines.append("")
    adm = report.get("admob", {})
    lines.append("## 3. Google AdMob")
    if adm.get("status") == "ok":
        ns = adm.get("network_summary", {})
        lines.append(f"- Account: `{adm.get('account_name')}` | Apps: {len(adm.get('apps', []))} | Ad Units: {len(adm.get('ad_units', []))}")
        if ns:
            lines.append(
                f"- **Last {report['window_days']}d:** Earnings={ns.get('estimated_earnings', 0)} {adm.get('currency_code', 'USD')} | "
                f"Impressions={ns.get('impressions', 0)} | Matched={ns.get('matched_requests', 0)} | "
                f"Clicks={ns.get('clicks', 0)}"
            )
        elif adm.get("report_error"):
            lines.append(f"- Report note: {adm['report_error']}")
    else:
        lines.append(f"- Status: `{adm.get('status')}` ({adm.get('error', adm.get('note', 'unknown'))})")

    lines.append("")
    sc = report.get("search_console", {})
    lines.append("## 4. Google Search Console")
    if sc.get("status") == "ok":
        lines.append(f"- Site: `{sc.get('site_url')}` ({sc.get('start_date')} to {sc.get('end_date')})")
        if sc.get("top_queries"):
            lines.append("| Query | Clicks | Impressions | CTR % | Pos |")
            lines.append("| :--- | ---: | ---: | ---: | ---: |")
            for q in sc["top_queries"][:10]:
                lines.append(
                    f"| `{q['query']}` | {q['clicks']} | {q['impressions']} | {q['ctr_pct']} | {q['position']} |"
                )
    else:
        lines.append(f"- Status: `{sc.get('status')}` ({sc.get('error', 'unknown')})")
        if sc.get("site_entries"):
            entries_txt = ", ".join(
                f"`{e.get('siteUrl')}` ({e.get('permissionLevel')})"
                for e in sc["site_entries"]
            )
            lines.append(f"- Visible Site Entries: {entries_txt}")

    growth_actions = report.get("growth_actions", [])
    if growth_actions:
        lines.append("")
        lines.append("## 5. Otomatik Buyume Onerileri")
        for bullet in growth_actions:
            lines.append(f"- {bullet}")

    lines.append("")
    return "\n".join(lines).replace("—", "-")


def main(argv: Optional[List[str]] = None) -> int:
    parser = argparse.ArgumentParser(description="EB Studio Read-Only Google Insights Sync")
    parser.add_argument("--auth", action="store_true", help="Run interactive browser OAuth consent flow first")
    parser.add_argument("--sync", action="store_true", help="Fetch fresh stats using saved token (default)")
    parser.add_argument("--property-id", default=DEFAULT_GA4_PROPERTY_ID, help="Numeric GA4 property ID")
    parser.add_argument("--site-url", default=DEFAULT_SEARCH_CONSOLE_SITE, help="Search Console site URL")
    parser.add_argument("--days", type=int, default=28, help="Lookback window in days")
    parser.add_argument("--no-search-console", action="store_true", help="Skip Search Console scope/query")
    args = parser.parse_args(argv)

    scopes = [s for s in READONLY_SCOPES if not (args.no_search_console and "webmasters" in s)]
    creds = get_credentials(force_auth=args.auth, scopes=scopes)

    report: Dict[str, Any] = {
        "generated_at_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "window_days": args.days,
        "ga4": fetch_ga4(creds, args.property_id, args.days),
        "adsense": fetch_adsense(creds, args.days),
        "admob": fetch_admob(creds, args.days),
    }
    if not args.no_search_console:
        report["search_console"] = fetch_search_console(creds, args.site_url, args.days)
    else:
        report["search_console"] = {"status": "skipped"}

    report["growth_actions"] = compute_growth_actions(report)

    os.makedirs(OUTPUT_DIR, exist_ok=True)
    with open(REPORT_JSON_PATH, "w", encoding="utf-8") as f:
        json.dump(report, f, indent=2, ensure_ascii=False)
        f.write("\n")

    md = render_markdown(report)
    with open(REPORT_MD_PATH, "w", encoding="utf-8") as f:
        f.write(md)

    print(
        f"[Insights] GA4={report['ga4']['status']} | AdSense={report['adsense']['status']} | "
        f"AdMob={report['admob']['status']} | GSC={report['search_console']['status']}"
    )
    print(f"[Insights] Saved JSON -> {REPORT_JSON_PATH}")
    print(f"[Insights] Saved MD   -> {REPORT_MD_PATH}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
