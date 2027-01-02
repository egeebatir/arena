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
    for n in data.get("notes") or []:
        lines.append(f"- {n}")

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
        }, indent=2, ensure_ascii=False))
        return 0
    except Exception as exc:
        print(f"ADMOB_WEEKLY_REPORT_ERROR: {_extract_http_error(exc)}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
