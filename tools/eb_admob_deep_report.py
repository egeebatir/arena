#!/usr/bin/env python3
"""
EB Studiyo Deep AdMob Monetization Analyzer & Weekly Report Generator (Read-Only).

Pulls live AdMob API v1 data (7d vs previous 7d WoW, 28d totals, Ad Unit & Format
breakdown, Country eCPM breakdown, and 14-day daily trend), generates actionable
monetization notes, and writes:
  - futbol/output/ADMOB_WEEKLY_REPORT.md
  - futbol/output/ADMOB_WEEKLY_REPORT.json
  - futbol/output/admob_weekly_history.json
"""
from __future__ import annotations

import argparse
import datetime
import io
import json
import os
import sys
import urllib.error
import urllib.request
from typing import Any, Dict, List, Optional, Tuple

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
elif hasattr(sys.stdout, "buffer") and getattr(sys.stdout, "encoding", "").lower() != "utf-8":
    sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding="utf-8", errors="replace")

TOOLS_DIR = os.path.dirname(os.path.abspath(__file__))
FUTBOL_DIR = os.path.dirname(TOOLS_DIR)
OUTPUT_DIR = os.path.join(FUTBOL_DIR, "output")
if TOOLS_DIR not in sys.path:
    sys.path.insert(0, TOOLS_DIR)

from googleapiclient.discovery import build
from eb_google_insights import get_credentials, _extract_http_error

REPORT_MD_PATH = os.path.join(OUTPUT_DIR, "ADMOB_WEEKLY_REPORT.md")
REPORT_JSON_PATH = os.path.join(OUTPUT_DIR, "ADMOB_WEEKLY_REPORT.json")
HISTORY_JSON_PATH = os.path.join(OUTPUT_DIR, "admob_weekly_history.json")

APP_ADS_TXT_URL = "https://ebstudyo.com/app-ads.txt"
REMOTE_AD_CONFIG_URL = "https://www.ebstudyo.com/api/ad_config.json"
EXPECTED_PUB_ID = "pub-7323450546679743"
EXPECTED_CERT_ID = "f08c47fec0942fa0"
LOCAL_AD_CONFIG_PATH = os.path.join(
    os.path.dirname(FUTBOL_DIR),
    "Bol Gol Futbol",
    "webfutbol",
    "api",
    "ad_config.json",
)

AD_CONFIG_COMPARE_KEYS = [
    "schema_version",
    "ads_enabled",
    "banner_enabled",
    "interstitial_enabled",
    "rewarded_enabled",
    "app_open_enabled",
    "app_open_min_bg_sec",
    "app_open_min_interval_sec",
    "app_open_fullscreen_shield_sec",
    "app_open_grace_matches",
    "app_open_max_per_session",
    "interstitial_grace_matches",
    "interstitial_every_n_matches",
    "interstitial_min_interval_sec",
    "interstitial_rewarded_shield_sec",
    "rewarded_ad_cooldown_sec",
    "rewarded_coin_amount",
    "post_match_reward_multiplier",
    "max_ad_content_rating",
    "updated_at_utc",
]

KPI_TARGET_SPECS = [
    ("interstitial", "show_rate_pct", 65.0, "Interstitial Show Rate"),
    ("rewarded", "show_rate_pct", 50.0, "Rewarded Show Rate"),
    ("app_open", "show_rate_pct", 50.0, "App Open Show Rate"),
    ("banner", "match_rate_pct", 75.0, "Banner Match Rate"),
]

ALL_METRICS = [
    "ESTIMATED_EARNINGS",
    "AD_REQUESTS",
    "MATCHED_REQUESTS",
    "MATCH_RATE",
    "IMPRESSIONS",
    "SHOW_RATE",
    "CLICKS",
    "IMPRESSION_CTR",
    "IMPRESSION_RPM",
]


def _date_dict(d: datetime.date) -> Dict[str, int]:
    return {"year": d.year, "month": d.month, "day": d.day}


def _parse_metrics(mets: Dict[str, Any]) -> Dict[str, Any]:
    earnings = int(mets.get("ESTIMATED_EARNINGS", {}).get("microsValue", 0) or 0) / 1_000_000.0
    reqs = int(mets.get("AD_REQUESTS", {}).get("integerValue", 0) or 0)
    matched = int(mets.get("MATCHED_REQUESTS", {}).get("integerValue", 0) or 0)
    imps = int(mets.get("IMPRESSIONS", {}).get("integerValue", 0) or 0)
    clicks = int(mets.get("CLICKS", {}).get("integerValue", 0) or 0)
    match_rate = float(mets.get("MATCH_RATE", {}).get("doubleValue", 0.0) or 0.0) * 100.0
    show_rate = float(mets.get("SHOW_RATE", {}).get("doubleValue", 0.0) or 0.0) * 100.0
    ctr = float(mets.get("IMPRESSION_CTR", {}).get("doubleValue", 0.0) or 0.0) * 100.0
    ecpm = float(mets.get("IMPRESSION_RPM", {}).get("doubleValue", 0.0) or 0.0)
    return {
        "earnings": round(earnings, 4),
        "requests": reqs,
        "matched": matched,
        "match_rate_pct": round(match_rate, 2),
        "impressions": imps,
        "show_rate_pct": round(show_rate, 2),
        "clicks": clicks,
        "ctr_pct": round(ctr, 2),
        "ecpm": round(ecpm, 4),
    }


def _aggregate_rows(rows: List[Dict[str, Any]]) -> Dict[str, Any]:
    earnings = sum(r["earnings"] for r in rows)
    reqs = sum(r["requests"] for r in rows)
    matched = sum(r["matched"] for r in rows)
    imps = sum(r["impressions"] for r in rows)
    clicks = sum(r["clicks"] for r in rows)
    return {
        "earnings": round(earnings, 4),
        "requests": reqs,
        "matched": matched,
        "match_rate_pct": round((matched / reqs) * 100.0, 2) if reqs > 0 else 0.0,
        "impressions": imps,
        "show_rate_pct": round((imps / matched) * 100.0, 2) if matched > 0 else 0.0,
        "clicks": clicks,
        "ctr_pct": round((clicks / imps) * 100.0, 2) if imps > 0 else 0.0,
        "ecpm": round((earnings / imps) * 1000.0, 4) if imps > 0 else 0.0,
    }


def _run_network_report(
    svc: Any,
    acct_name: str,
    currency: str,
    start_date: datetime.date,
    end_date: datetime.date,
    dimensions: List[str],
    sort_dim: Optional[str] = None,
    sort_metric: Optional[str] = None,
) -> List[Dict[str, Any]]:
    spec: Dict[str, Any] = {
        "dateRange": {
            "startDate": _date_dict(start_date),
            "endDate": _date_dict(end_date),
        },
        "dimensions": dimensions,
        "metrics": ALL_METRICS,
        "localizationSettings": {"currencyCode": currency},
    }
    if sort_metric:
        spec["sortConditions"] = [{"metric": sort_metric, "order": "DESCENDING"}]
    elif sort_dim:
        spec["sortConditions"] = [{"dimension": sort_dim, "order": "ASCENDING"}]

    resp = svc.accounts().networkReport().generate(
        parent=acct_name,
        body={"reportSpec": spec},
    ).execute()

    out: List[Dict[str, Any]] = []
    for entry in resp:
        row = entry.get("row")
        if not row:
            continue
        dims = row.get("dimensionValues", {})
        mets = row.get("metricValues", {})
        rec = _parse_metrics(mets)
        for d in dimensions:
            dv = dims.get(d, {})
            rec[d.lower()] = dv.get("displayLabel") or dv.get("value") or ""
            rec[f"{d.lower()}_raw"] = dv.get("value") or ""
        out.append(rec)
    return out


def _pct_delta(curr: float, prev: float) -> str:
    if prev <= 0:
        return "yeni" if curr > 0 else "0%"
    diff = ((curr - prev) / prev) * 100.0
    sign = "+" if diff > 0 else ""
    return f"{sign}{diff:.1f}%"


def _http_get_text(url: str, timeout: float = 10.0) -> Dict[str, Any]:
    req = urllib.request.Request(
        url,
        headers={
            "User-Agent": "EBStudioAdMobAudit/1.0",
            "Cache-Control": "no-cache",
            "Accept": "text/plain, application/json, */*",
        },
        method="GET",
    )
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            status = int(resp.getcode() or 0)
            body = resp.read().decode("utf-8", errors="replace")
            return {
                "url": url,
                "ok": status == 200,
                "status_code": status,
                "body": body,
                "error": None,
            }
    except urllib.error.HTTPError as exc:
        body = ""
        try:
            body = exc.read().decode("utf-8", errors="replace")
        except Exception:
            body = ""
        return {
            "url": url,
            "ok": False,
            "status_code": int(exc.code),
            "body": body,
            "error": f"HTTP {exc.code}: {exc.reason}",
        }
    except Exception as exc:
        return {
            "url": url,
            "ok": False,
            "status_code": None,
            "body": "",
            "error": str(exc),
        }


def check_app_ads_txt() -> Dict[str, Any]:
    resp = _http_get_text(APP_ADS_TXT_URL)
    body = resp.get("body", "")
    has_pub_id = EXPECTED_PUB_ID in body
    has_cert_id = EXPECTED_CERT_ID in body
    matching_lines = [
        line.strip()
        for line in body.splitlines()
        if EXPECTED_PUB_ID in line or EXPECTED_CERT_ID in line
    ]
    healthy = bool(resp["ok"] and has_pub_id and has_cert_id)
    return {
        "url": APP_ADS_TXT_URL,
        "http_status": resp["status_code"],
        "http_ok": resp["ok"],
        "has_pub_id": has_pub_id,
        "expected_pub_id": EXPECTED_PUB_ID,
        "has_cert_id": has_cert_id,
        "expected_cert_id": EXPECTED_CERT_ID,
        "healthy": healthy,
        "matching_lines": matching_lines,
        "error": resp["error"],
    }


def check_ad_config_sync() -> Dict[str, Any]:
    local_cfg: Dict[str, Any] = {}
    local_error: Optional[str] = None
    if os.path.isfile(LOCAL_AD_CONFIG_PATH):
        try:
            with open(LOCAL_AD_CONFIG_PATH, "r", encoding="utf-8") as fh:
                parsed = json.load(fh)
            if isinstance(parsed, dict):
                local_cfg = parsed
            else:
                local_error = "Local ad_config.json root is not a JSON object"
        except Exception as exc:
            local_error = str(exc)
    else:
        local_error = f"Local file not found: {LOCAL_AD_CONFIG_PATH}"

    resp = _http_get_text(REMOTE_AD_CONFIG_URL)
    remote_cfg: Dict[str, Any] = {}
    remote_error = resp["error"]
    if resp["ok"]:
        try:
            parsed = json.loads(resp["body"])
            if isinstance(parsed, dict):
                remote_cfg = parsed
            else:
                remote_error = "Remote ad_config.json root is not a JSON object"
        except Exception as exc:
            remote_error = f"Invalid JSON from remote: {exc}"

    diffs: List[Dict[str, Any]] = []
    if local_cfg and remote_cfg:
        for key in AD_CONFIG_COMPARE_KEYS:
            live_val = remote_cfg.get(key)
            local_val = local_cfg.get(key)
            if live_val != local_val:
                diffs.append({
                    "field": key,
                    "live": live_val,
                    "local_staged": local_val,
                })

    live_rating = remote_cfg.get("max_ad_content_rating")
    local_rating = local_cfg.get("max_ad_content_rating")
    return {
        "remote_url": REMOTE_AD_CONFIG_URL,
        "local_path": LOCAL_AD_CONFIG_PATH,
        "http_status": resp["status_code"],
        "remote_ok": bool(resp["ok"] and remote_cfg and not remote_error),
        "remote_error": remote_error,
        "local_ok": bool(local_cfg and not local_error),
        "local_error": local_error,
        "in_sync": bool(remote_cfg and local_cfg and not diffs),
        "diff_count": len(diffs),
        "diffs": diffs,
        "live_max_ad_content_rating": live_rating,
        "local_max_ad_content_rating": local_rating,
        "live_snapshot": {k: remote_cfg.get(k) for k in AD_CONFIG_COMPARE_KEYS} if remote_cfg else {},
        "local_snapshot": {k: local_cfg.get(k) for k in AD_CONFIG_COMPARE_KEYS} if local_cfg else {},
    }


def build_kpi_targets(by_unit_28d: List[Dict[str, Any]]) -> List[Dict[str, Any]]:
    by_fmt: Dict[str, List[Dict[str, Any]]] = {}
    for row in by_unit_28d:
        fmt = str(row.get("format") or "").strip().lower()
        if fmt:
            by_fmt.setdefault(fmt, []).append(row)

    results: List[Dict[str, Any]] = []
    for fmt, metric_key, target_pct, label in KPI_TARGET_SPECS:
        rows = by_fmt.get(fmt, [])
        agg = _aggregate_rows(rows) if rows else {
            "requests": 0,
            "matched": 0,
            "impressions": 0,
            "match_rate_pct": 0.0,
            "show_rate_pct": 0.0,
        }
        denom = agg["matched"] if metric_key == "show_rate_pct" else agg["requests"]
        actual_pct = float(agg[metric_key]) if denom > 0 else None
        if actual_pct is None:
            status = "NO_DATA"
            gap_pp = None
        elif actual_pct >= target_pct:
            status = "PASS"
            gap_pp = round(actual_pct - target_pct, 2)
        else:
            status = "BELOW_TARGET"
            gap_pp = round(actual_pct - target_pct, 2)

        results.append({
            "label": label,
            "format": fmt,
            "metric": metric_key,
            "target_pct": target_pct,
            "actual_pct": round(actual_pct, 2) if actual_pct is not None else None,
            "gap_pp": gap_pp,
            "numerator": agg["impressions"] if metric_key == "show_rate_pct" else agg["matched"],
            "denominator": denom,
            "status": status,
        })
    return results


def _build_notes(data: Dict[str, Any]) -> List[str]:
    notes: List[str] = []
    cur = data["currency_code"]
    s7 = data["summary_7d"]
    p7 = data["summary_prev_7d"]
    s28 = data["summary_28d"]

    # 1. Revenue pace vs $100/week Master Goal
    notes.append(
        f"Gelir Hizi: Son 7 gun {s7['earnings']:.4f} {cur} (onceki 7 gun: {p7['earnings']:.4f} {cur}, degisim: {_pct_delta(s7['earnings'], p7['earnings'])}). "
        f"Haftalik $100 hedefine ulasmak icin mevcut eCPM ({s7['ecpm']:.2f} {cur}) ile yaklasik "
        f"{int((100.0 / max(s7['ecpm'], 0.25)) * 1000):,} haftalik gosterim gerekiyor."
    )

    # 2. Show Rate diagnostic (wasted matched requests!)
    if s28["matched"] >= 20 and s28["show_rate_pct"] < 70.0:
        wasted = s28["matched"] - s28["impressions"]
        notes.append(
            f"[KRITIK - SHOW RATE] Son 28 gunde Show Rate %{s28['show_rate_pct']:.1f} ({s28['impressions']}/{s28['matched']} eslesen istek). "
            f"{wasted} yuklenen reklam hic gosterilmeden harcanmis! Interstitial/Rewarded on-yukleme (preload) zamanlamasini sadece gercekten gosterilecek ekranlara daraltmak eCPM ve doluluk skorunu artirir."
        )
    elif s28["matched"] >= 20:
        notes.append(f"[SAGLIKLI - SHOW RATE] Son 28 gunde Show Rate %{s28['show_rate_pct']:.1f} seviyesinde.")

    # 3. Match Rate diagnostic
    if s28["requests"] >= 20 and s28["match_rate_pct"] < 80.0:
        notes.append(
            f"[UYARI - MATCH RATE] Doluluk orani %{s28['match_rate_pct']:.1f} ({s28['matched']}/{s28['requests']} istek). "
            f"Reklam birimi eCPM taban (floor) ayarlarini veya mediation kaynaklarini gozden gecir."
        )

    # 4. Format & Ad Unit analysis
    units = data.get("by_ad_unit_28d") or []
    active_units = [u for u in units if u["impressions"] > 0]
    zero_units = [u for u in data.get("ad_units", []) if u.get("name") not in {x.get("ad_unit") for x in active_units}]
    if active_units:
        best_ecpm = max(active_units, key=lambda x: x["ecpm"])
        top_rev = max(active_units, key=lambda x: x["earnings"])
        notes.append(
            f"[FORMAT] En yuksek gelir getiren birim: '{top_rev['ad_unit']}' ({top_rev['format']}, {top_rev['earnings']:.4f} {cur}, {top_rev['impressions']} gosterim). "
            f"En yuksek eCPM: '{best_ecpm['ad_unit']}' ({best_ecpm['ecpm']:.2f} {cur})."
        )
        for u in active_units:
            if u["matched"] >= 10 and u["show_rate_pct"] < 55.0:
                notes.append(
                    f"[BIRIM VERIMSIZLIGI] '{u['ad_unit']}' ({u['format']}) Show Rate sadece %{u['show_rate_pct']:.1f} ({u['impressions']}/{u['matched']}). "
                    f"Gereksiz preload veya kullanicinin ekrandan erken cikisi incelenmeli."
                )
    if zero_units:
        names = ", ".join(u.get("name", "?") for u in zero_units[:5])
        notes.append(
            f"[PASIF BIRIMLER] Son 28 gunde hic gosterim almayan {len(zero_units)} AdMob birimi var: {names}. "
            f"Uygulama icinde tetiklenmiyorsa (orn. Rewarded/Interstitial) stratejik odullu yerlesim eklenebilir."
        )

    # 5. Country eCPM analysis
    countries = [c for c in (data.get("by_country_28d") or []) if c["impressions"] > 0]
    if countries:
        top_imp_c = max(countries, key=lambda x: x["impressions"])
        top_ecpm_c = max(countries, key=lambda x: x["ecpm"])
        notes.append(
            f"[ULKE DAGILIMI] En cok gosterim: {top_imp_c['country']} ({top_imp_c['impressions']} gosterim, eCPM {top_imp_c['ecpm']:.2f} {cur}). "
            f"En yuksek eCPM: {top_ecpm_c['country']} (eCPM {top_ecpm_c['ecpm']:.2f} {cur}, {top_ecpm_c['impressions']} gosterim)."
        )
        if top_ecpm_c["country"] != top_imp_c["country"] and top_ecpm_c["ecpm"] > max(top_imp_c["ecpm"] * 1.8, 0.5):
            notes.append(
                f"[BUYUME FIRSATI] {top_ecpm_c['country']} eCPM degeri {top_imp_c['country']} ulkesinin {top_ecpm_c['ecpm'] / max(top_imp_c['ecpm'], 0.01):.1f} kati. "
                f"EN YouTube kanali (@EB_Studioo) ve cok dilli ASO ile Tier-1 indirme payini artirmak geliri carpan etkisiyle buyutur."
            )

    return notes


def run_deep_admob_report() -> Dict[str, Any]:
    creds = get_credentials(force_auth=False)
    svc = build("admob", "v1", credentials=creds, cache_discovery=False)

    accts = svc.accounts().list().execute().get("account", [])
    if not accts:
        raise RuntimeError("No AdMob account returned for the authenticated user.")

    acct = accts[0]
    acct_name = acct["name"]
    currency = acct.get("currencyCode", "EUR")

    apps_raw = svc.accounts().apps().list(parent=acct_name).execute().get("apps", [])
    apps = [
        {
            "app_id": a.get("appId"),
            "platform": a.get("platform"),
            "approval_state": a.get("appApprovalState"),
            "display_name": (a.get("manualAppInfo") or {}).get("displayName") or (a.get("linkedAppInfo") or {}).get("displayName") or "",
        }
        for a in apps_raw
    ]

    units_raw = svc.accounts().adUnits().list(parent=acct_name).execute().get("adUnits", [])
    ad_units = [
        {
            "ad_unit_id": u.get("adUnitId"),
            "name": u.get("displayName"),
            "format": u.get("adFormat"),
        }
        for u in units_raw
    ]

    today = datetime.date.today()
    start_7d = today - datetime.timedelta(days=6)
    end_prev_7d = start_7d - datetime.timedelta(days=1)
    start_prev_7d = end_prev_7d - datetime.timedelta(days=6)
    start_14d = today - datetime.timedelta(days=13)
    start_28d = today - datetime.timedelta(days=27)

    by_unit_7d = _run_network_report(svc, acct_name, currency, start_7d, today, ["AD_UNIT", "FORMAT"], sort_metric="ESTIMATED_EARNINGS")
    by_unit_prev_7d = _run_network_report(svc, acct_name, currency, start_prev_7d, end_prev_7d, ["AD_UNIT", "FORMAT"], sort_metric="ESTIMATED_EARNINGS")
    by_unit_28d = _run_network_report(svc, acct_name, currency, start_28d, today, ["AD_UNIT", "FORMAT"], sort_metric="ESTIMATED_EARNINGS")
    by_country_28d = _run_network_report(svc, acct_name, currency, start_28d, today, ["COUNTRY"], sort_metric="ESTIMATED_EARNINGS")
    daily_14d = _run_network_report(svc, acct_name, currency, start_14d, today, ["DATE"], sort_dim="DATE")

    summary_7d = _aggregate_rows(by_unit_7d)
    summary_prev_7d = _aggregate_rows(by_unit_prev_7d)
    summary_28d = _aggregate_rows(by_unit_28d)
    kpi_targets = build_kpi_targets(by_unit_28d)
    app_ads_health = check_app_ads_txt()
    ad_config_sync = check_ad_config_sync()

    data: Dict[str, Any] = {
        "generated_at_utc": datetime.datetime.now(datetime.timezone.utc).isoformat(),
        "account_name": acct_name,
        "publisher_id": acct.get("publisherId", ""),
        "currency_code": currency,
        "windows": {
            "current_7d": f"{start_7d.isoformat()} -> {today.isoformat()}",
            "previous_7d": f"{start_prev_7d.isoformat()} -> {end_prev_7d.isoformat()}",
            "last_28d": f"{start_28d.isoformat()} -> {today.isoformat()}",
        },
        "apps": apps,
        "ad_units": ad_units,
        "summary_7d": summary_7d,
        "summary_prev_7d": summary_prev_7d,
        "summary_28d": summary_28d,
        "kpi_targets": kpi_targets,
        "health_checks": {
            "app_ads_txt": app_ads_health,
            "ad_config_sync": ad_config_sync,
        },
        "by_ad_unit_7d": by_unit_7d,
        "by_ad_unit_28d": by_unit_28d,
        "by_country_28d": by_country_28d[:15],
        "daily_14d": daily_14d,
    }
    data["notes"] = _build_notes(data)

    os.makedirs(OUTPUT_DIR, exist_ok=True)
    with open(REPORT_JSON_PATH, "w", encoding="utf-8") as fh:
        json.dump(data, fh, indent=2, ensure_ascii=False)

    # Append weekly snapshot to history
    history: List[Dict[str, Any]] = []
    if os.path.isfile(HISTORY_JSON_PATH):
        try:
            with open(HISTORY_JSON_PATH, "r", encoding="utf-8") as hf:
                history = json.load(hf)
        except Exception:
            history = []
    snap = {
        "date": today.isoformat(),
        "generated_at_utc": data["generated_at_utc"],
        "currency": currency,
        "summary_7d": summary_7d,
        "summary_28d": summary_28d,
    }
    history = [h for h in history if h.get("date") != today.isoformat()]
    history.append(snap)
    history = history[-52:]
    with open(HISTORY_JSON_PATH, "w", encoding="utf-8") as hf:
        json.dump(history, hf, indent=2, ensure_ascii=False)

    # Render Markdown Report
    md = render_markdown(data)
    with open(REPORT_MD_PATH, "w", encoding="utf-8") as mf:
        mf.write(md)

    return data


def render_markdown(data: Dict[str, Any]) -> str:
    cur = data["currency_code"]
    s7 = data["summary_7d"]
    p7 = data["summary_prev_7d"]
    s28 = data["summary_28d"]

    lines: List[str] = [
        f"# EB Stüdyo Haftalık Derin AdMob Analiz Raporu ({data['generated_at_utc'][:10]})",
        "",
        f"- **Hesap:** `{data['account_name']}` | **Para Birimi:** `{cur}` | **Uygulama Sayısı:** {len(data['apps'])} | **Reklam Birimi:** {len(data['ad_units'])}",
        f"- **Son 7 Gün ({data['windows']['current_7d']}):** Gelir=`{s7['earnings']:.4f} {cur}` ({_pct_delta(s7['earnings'], p7['earnings'])} WoW) | İstek=`{s7['requests']}` | Eşleşen=`{s7['matched']}` (Match `%{s7['match_rate_pct']}`) | Gösterim=`{s7['impressions']}` (Show `%{s7['show_rate_pct']}`) | Tıklama=`{s7['clicks']}` (CTR `%{s7['ctr_pct']}`) | eCPM=`{s7['ecpm']:.2f} {cur}`",
        f"- **Son 28 Gün ({data['windows']['last_28d']}):** Gelir=`{s28['earnings']:.4f} {cur}` | İstek=`{s28['requests']}` | Eşleşen=`{s28['matched']}` (Match `%{s28['match_rate_pct']}`) | Gösterim=`{s28['impressions']}` (Show `%{s28['show_rate_pct']}`) | Tıklama=`{s28['clicks']}` (CTR `%{s28['ctr_pct']}`) | eCPM=`{s28['ecpm']:.2f} {cur}`",
        "",
        "## 1. Reklam Birimi & Format Performansı (Son 28 Gün)",
        "| Reklam Birimi | Format | Gelir | İstek | Eşleşen | Match % | Gösterim | Show % | Tıklama | CTR % | eCPM |",
        "|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|",
    ]
    for u in data.get("by_ad_unit_28d") or []:
        lines.append(
            f"| `{u['ad_unit']}` | `{u['format']}` | {u['earnings']:.4f} {cur} | {u['requests']} | {u['matched']} | %{u['match_rate_pct']} | {u['impressions']} | %{u['show_rate_pct']} | {u['clicks']} | %{u['ctr_pct']} | {u['ecpm']:.2f} {cur} |"
        )

    lines.extend([
        "",
        "## 2. Ülke Bazlı Performans & eCPM Analizi (Son 28 Gün)",
        "| Ülke | Gelir | İstek | Eşleşen | Match % | Gösterim | Show % | Tıklama | eCPM |",
        "|---|---:|---:|---:|---:|---:|---:|---:|---:|",
    ])
    for c in data.get("by_country_28d") or []:
        lines.append(
            f"| {c['country']} | {c['earnings']:.4f} {cur} | {c['requests']} | {c['matched']} | %{c['match_rate_pct']} | {c['impressions']} | %{c['show_rate_pct']} | {c['clicks']} | {c['ecpm']:.2f} {cur} |"
        )

    lines.extend([
        "",
        "## 3. Günlük Trend (Son 14 Gün)",
        "| Tarih | Gelir | İstek | Eşleşen | Gösterim | Show % | Tıklama | eCPM |",
        "|---|---:|---:|---:|---:|---:|---:|---:|",
    ])
    for d in data.get("daily_14d") or []:
        raw_d = str(d.get("date_raw") or d.get("date") or "")
        fmt_d = f"{raw_d[:4]}-{raw_d[4:6]}-{raw_d[6:8]}" if len(raw_d) == 8 else raw_d
        lines.append(
            f"| `{fmt_d}` | {d['earnings']:.4f} {cur} | {d['requests']} | {d['matched']} | {d['impressions']} | %{d['show_rate_pct']} | {d['clicks']} | {d['ecpm']:.2f} {cur} |"
        )

    lines.extend([
        "",
        "## 4. Derin Analiz Notları & Optimizasyon Önerileri",
    ])

    kpi_targets = data.get("kpi_targets") or []
    if kpi_targets:
        lines.extend([
            "",
            "### KPI Hedef Rozetleri (Son 28 Gün)",
            "| Metrik | Canlı Değer | Hedef | Fark | Durum |",
            "|---|---:|---:|---:|---|",
        ])
        for kt in kpi_targets:
            actual = kt.get("actual_pct")
            target = kt.get("target_pct")
            gap = kt.get("gap_pp")
            status = kt.get("status")
            if status == "PASS":
                badge = "[OK / HEDEFE ULASTI]"
            elif status == "BELOW_TARGET":
                badge = "[HEDEF ALTINDA]"
            else:
                badge = "[VERI YOK]"
            actual_str = f"%{actual:.2f} ({kt['numerator']}/{kt['denominator']})" if actual is not None else "Veri yok"
            gap_str = f"{gap:+.2f} puan" if gap is not None else "-"
            lines.append(
                f"| **{kt['label']}** | {actual_str} | >=%{target:.0f} | {gap_str} | {badge} |"
            )
        lines.append("")

    for n in data.get("notes") or []:
        lines.append(f"- {n}")

    health = data.get("health_checks") or {}
    app_ads = health.get("app_ads_txt") or {}
    cfg_sync = health.get("ad_config_sync") or {}

    lines.extend([
        "",
        "## 5. Canlı Yapılandırma & `app-ads.txt` Sağlık Denetimi",
    ])

    if app_ads:
        ads_badge = "[OK]" if app_ads.get("healthy") else "[SORUN]"
        pub_mark = "VAR" if app_ads.get("has_pub_id") else "YOK"
        cert_mark = "VAR" if app_ads.get("has_cert_id") else "YOK"
        err_part = f" | Hata: `{app_ads['error']}`" if app_ads.get("error") else ""
        lines.append(
            f"- **`app-ads.txt` ({app_ads.get('url')}):** {ads_badge} HTTP `{app_ads.get('http_status')}` | "
            f"`{app_ads.get('expected_pub_id')}`: **{pub_mark}** | "
            f"`{app_ads.get('expected_cert_id')}`: **{cert_mark}**{err_part}"
        )

    if cfg_sync:
        if not cfg_sync.get("remote_ok"):
            cfg_badge = "[CANLI OKUMA HATASI]"
        elif not cfg_sync.get("local_ok"):
            cfg_badge = "[YEREL OKUMA HATASI]"
        elif cfg_sync.get("in_sync"):
            cfg_badge = "[SENKRON]"
        else:
            cfg_badge = f"[FARK VAR: {cfg_sync.get('diff_count')} alan]"

        err_bits: List[str] = []
        if cfg_sync.get("remote_error"):
            err_bits.append(f"canli hata: `{cfg_sync['remote_error']}`")
        if cfg_sync.get("local_error"):
            err_bits.append(f"yerel hata: `{cfg_sync['local_error']}`")
        err_str = f" | {', '.join(err_bits)}" if err_bits else ""
        lines.append(
            f"- **`ad_config.json` Canlı vs Yerel:** {cfg_badge} HTTP `{cfg_sync.get('http_status')}` | "
            f"`max_ad_content_rating` Canlı=`{cfg_sync.get('live_max_ad_content_rating')}` / Yerel=`{cfg_sync.get('local_max_ad_content_rating')}`{err_str}"
        )

        diffs = cfg_sync.get("diffs") or []
        if diffs:
            lines.extend([
                "",
                "| Alan | Canlı (ebstudyo.com) | Yerel (Staged) |",
                "|---|---:|---:|",
            ])
            for df in diffs:
                lines.append(f"| `{df['field']}` | `{df['live']}` | `{df['local_staged']}` |")

    lines.append("")
    return "\n".join(lines).replace("\u2014", "-")


def main() -> int:
    parser = argparse.ArgumentParser(description="EB Stüdyo Deep AdMob Weekly Report")
    parser.parse_args()
    try:
        data = run_deep_admob_report()
        print(f"ADMOB_WEEKLY_REPORT_OK: {REPORT_MD_PATH}")
        print(json.dumps({
            "currency": data["currency_code"],
            "summary_7d": data["summary_7d"],
            "summary_28d": data["summary_28d"],
            "ad_units_active": len([u for u in data["by_ad_unit_28d"] if u["impressions"] > 0]),
            "countries_active": len([c for c in data["by_country_28d"] if c["impressions"] > 0]),
            "notes_count": len(data["notes"]),
            "kpi_targets": data.get("kpi_targets", []),
            "app_ads_healthy": (data.get("health_checks", {}).get("app_ads_txt", {}) or {}).get("healthy"),
            "ad_config_in_sync": (data.get("health_checks", {}).get("ad_config_sync", {}) or {}).get("in_sync"),
            "ad_config_diff_count": (data.get("health_checks", {}).get("ad_config_sync", {}) or {}).get("diff_count"),
        }, indent=2, ensure_ascii=False))
        return 0
    except Exception as exc:
        print(f"ADMOB_WEEKLY_REPORT_ERROR: {_extract_http_error(exc)}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
