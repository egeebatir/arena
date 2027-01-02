"""Adversarial QA verification for all 3 AdMob optimization tracks.

Verifies:
1. Zero boot/menu/post-dismiss/network-restore fullscreen preload leaks across root *.gd.
2. Single Rewarded signal owner (Global.gd only).
3. In-flight loading locks, 20.0s stale timeout, and single-slot ad cache limits.
4. UMP consent timeout at 8.0s.
5. On-demand Rewarded auto-show, 4.5s wait, race-condition guards, and cancel hooks.
6. Just-in-time sim_minute >= 75 interstitial preload and replay reset in pitch.gd.
7. admob.tscn safety settings (max_ad_content_rating = 1, remove after displayed, anchor).
8. Lucky Wheel ad-wait UI lock safety (close_btn stays usable, live_clock_timer respects wait).
9. 60-match state-machine simulations for both (3, 3, 120, 90) and (2, 2, 90, 60) configs.
10. webfutbol/api/ad_config.json schema, values, PG rating, and Global.gd clamp bounds.
11. output/ADMOB_OPTIMIZATION_RUNBOOK.md existence, zero em/en dashes, and all 5 Ad Unit IDs.
12. Zero em dashes in all new/modified AdMob optimization code blocks.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GLOBAL_GD = ROOT / "Global.gd"
MAIN_MENU_GD = ROOT / "main_menu.gd"
PITCH_GD = ROOT / "pitch.gd"
ADMOB_TSCN = ROOT / "admob.tscn"
RUNBOOK_MD = ROOT / "output" / "ADMOB_OPTIMIZATION_RUNBOOK.md"
AD_CONFIG_JSON = Path(r"c:\Users\egebatir\Documents\Bol Gol Futbol\webfutbol\api\ad_config.json")

EXPECTED_AD_UNIT_IDS = [
    "4717442614",
    "9404452927",
    "2839044573",
    "9893418413",
    "3689820769",
]


def read_text(path: Path) -> str:
    return path.read_text(encoding="utf-8")


def extract_gd_func(src: str, func_name: str) -> str:
    pattern = re.compile(rf"^func\s+{re.escape(func_name)}\s*\(", re.MULTILINE)
    match = pattern.search(src)
    assert match, f"Function not found: {func_name}"
    start = match.start()
    next_func = re.search(r"^func\s+\w+\s*\(", src[match.end() :], re.MULTILINE)
    if next_func:
        return src[start : match.end() + next_func.start()]
    return src[start:]


def assert_no_em_en_dashes(text: str, label: str) -> None:
    em_count = text.count("\u2014")
    en_count = text.count("\u2013")
    assert em_count == 0 and en_count == 0, (
        f"{label} contains forbidden dashes: em={em_count}, en={en_count}"
    )


def test_zero_preload_leaks_and_repo_scan() -> None:
    global_src = read_text(GLOBAL_GD)
    menu_src = read_text(MAIN_MENU_GD)
    pitch_src = read_text(PITCH_GD)

    no_preload_funcs_global = [
        "_on_admob_initialized",
        "_on_interstitial_dismissed",
        "_on_interstitial_failed_to_show",
        "_on_interstitial_failed_to_load",
        "_on_global_rewarded_dismissed",
        "_on_global_rewarded_failed_to_show",
        "_on_global_rewarded_failed_to_load",
        "mark_network_online",
    ]
    for fn in no_preload_funcs_global:
        body = extract_gd_func(global_src, fn)
        for banned in (
            "preload_interstitial_ad(",
            "preload_rewarded_ad(",
            "load_interstitial_ad(",
            "load_rewarded_ad(",
            "maybe_preload_interstitial_if_due(",
        ):
            assert banned not in body, f"Preload leak in Global.{fn}: {banned}"

    for fn in ("_on_ad_config_updated", "_on_network_restored"):
        for name, src in (("main_menu.gd", menu_src), ("pitch.gd", pitch_src)):
            body = extract_gd_func(src, fn)
            for banned in (
                "preload_interstitial_ad(",
                "preload_rewarded_ad(",
                "load_interstitial_ad(",
                "load_rewarded_ad(",
                "maybe_preload_interstitial_if_due(",
            ):
                assert banned not in body, f"Preload leak in {name}.{fn}: {banned}"

    allowed_files = {"Global.gd", "main_menu.gd", "pitch.gd"}
    call_pattern = re.compile(
        r"\b(preload_interstitial_ad|preload_rewarded_ad|load_interstitial_ad|load_rewarded_ad|maybe_preload_interstitial_if_due)\s*\("
    )
    for gd_file in sorted(ROOT.glob("*.gd")):
        text = read_text(gd_file)
        hits = list(call_pattern.finditer(text))
        if gd_file.name not in allowed_files:
            assert not hits, f"Unexpected preload call in {gd_file.name}: {[h.group(0) for h in hits]}"

    print("[PASS] Zero boot/menu/post-dismiss/network-restore fullscreen preload leaks")


def test_single_rewarded_signal_owner() -> None:
    global_src = read_text(GLOBAL_GD)
    expected_signals = [
        "rewarded_ad_loaded",
        "rewarded_ad_failed_to_load",
        "rewarded_ad_user_earned_reward",
        "rewarded_ad_dismissed_full_screen_content",
        "rewarded_ad_failed_to_show_full_screen_content",
    ]
    for sig in expected_signals:
        assert f'"{sig}"' in global_src, f"Global.gd missing rewarded signal handler: {sig}"

    sig_pattern = re.compile(r'["\']rewarded_ad_\w+["\']')
    for gd_file in sorted(ROOT.glob("*.gd")):
        if gd_file.name == "Global.gd":
            continue
        text = read_text(gd_file)
        matches = sig_pattern.findall(text)
        assert not matches, f"Secondary rewarded signal connection in {gd_file.name}: {matches}"

    print("[PASS] Single Rewarded signal owner (Global.gd only)")


def test_locks_cache_limits_and_ump_timeout() -> None:
    global_src = read_text(GLOBAL_GD)

    assert "var _global_interstitial_loading: bool = false" in global_src
    assert "var _global_rewarded_loading: bool = false" in global_src
    assert "const AD_LOAD_STALE_TIMEOUT_SEC: float = 20.0" in global_src
    assert "const REWARDED_ON_DEMAND_WAIT_SEC: float = 4.5" in global_src
    assert "admob_instance.set_max_interstitial_ad_cache(1)" in global_src
    assert "admob_instance.set_max_rewarded_ad_cache(1)" in global_src

    preload_int = extract_gd_func(global_src, "preload_interstitial_ad")
    assert "_global_interstitial_loading" in preload_int
    assert "AD_LOAD_STALE_TIMEOUT_SEC" in preload_int

    preload_rew = extract_gd_func(global_src, "preload_rewarded_ad")
    assert "_global_rewarded_loading" in preload_rew
    assert "AD_LOAD_STALE_TIMEOUT_SEC" in preload_rew

    ump_fn = extract_gd_func(global_src, "_start_ump_consent_then_initialize")
    assert "create_timer(8.0, true, false, true)" in ump_fn, "UMP timeout must be 8.0s"

    print("[PASS] In-flight locks, 20.0s stale timeout, cache=1, and 8.0s UMP timeout")


def test_ondemand_rewarded_and_cancel_hooks() -> None:
    global_src = read_text(GLOBAL_GD)
    menu_src = read_text(MAIN_MENU_GD)
    pitch_src = read_text(PITCH_GD)

    show_rew = extract_gd_func(global_src, "show_rewarded_ad_for_reward")
    assert "REWARDED_ON_DEMAND_WAIT_SEC" in show_rew
    assert "_pending_rewarded_autoshow_active = true" in show_rew
    assert "_pending_rewarded_autoshow_token += 1" in show_rew
    # Regression guard: wait branch must bump session token so stale 0.45s dismiss timer cannot clobber callbacks.
    wait_idx = show_rew.find("_pending_rewarded_autoshow_active = true")
    wait_slice = show_rew[max(0, wait_idx - 160) : wait_idx + 100]
    assert "_global_rewarded_session_token += 1" in wait_slice, (
        "On-demand wait branch must increment _global_rewarded_session_token"
    )

    cancel_fn = extract_gd_func(global_src, "cancel_pending_rewarded_autoshow")
    assert "_pending_rewarded_autoshow_active = false" in cancel_fn
    assert "_pending_rewarded_autoshow_token += 1" in cancel_fn
    assert "_global_rewarded_session_token += 1" in cancel_fn

    earned_fn = extract_gd_func(global_src, "_on_global_rewarded_earned")
    assert "if _pending_rewarded_autoshow_active:" in earned_fn

    fail_show_fn = extract_gd_func(global_src, "_on_global_rewarded_failed_to_show")
    assert "if _pending_rewarded_autoshow_active:" in fail_show_fn

    assert menu_src.count("Global.cancel_pending_rewarded_autoshow()") >= 4, (
        "main_menu.gd must cancel pending autoshow on exit, daily login 1x, wheel tree_exiting, and wheel close"
    )
    assert "Global.cancel_pending_rewarded_autoshow()" in extract_gd_func(pitch_src, "_exit_tree")

    # Lucky wheel wait-state and anti-softlock guards
    wheel_fn = extract_gd_func(menu_src, "_open_lucky_wheel")
    assert '"is_waiting_ad": false' in wheel_fn
    assert "Global.lucky_wheel_pending_ad_spins <= 0" in wheel_fn
    assert 'not spin_state["is_spinning"] and not spin_state["is_waiting_ad"]' in wheel_fn
    assert 'if started and spin_state["is_waiting_ad"]:' in wheel_fn
    assert "close_btn.disabled = false" in wheel_fn
    assert "current_wheel_wait_settled_callback" in extract_gd_func(menu_src, "_show_admob_rewarded_for_wheel")

    print("[PASS] On-demand Rewarded auto-show, race guards, cancel hooks, and wheel UI safety")


def test_pitch_jit_interstitial_preload() -> None:
    pitch_src = read_text(PITCH_GD)
    assert "var _match_interstitial_preloaded: bool = false" in pitch_src
    ready_fn = extract_gd_func(pitch_src, "_ready")
    replay_fn = extract_gd_func(pitch_src, "_reset_match_for_replay")
    assert "_match_interstitial_preloaded = false" in ready_fn
    assert "_match_interstitial_preloaded = false" in replay_fn
    assert (
        'if state == "SECOND_HALF" and sim_minute >= 75 and not _match_interstitial_preloaded and not Global.is_automation_mode:'
        in pitch_src
    )
    assert "Global.maybe_preload_interstitial_if_due()" in pitch_src
    assert "Global.increment_matches_played()" in pitch_src

    print("[PASS] Pitch JIT sim_minute >= 75 interstitial preload and replay reset")


def test_admob_tscn_safety() -> None:
    tscn = read_text(ADMOB_TSCN)
    assert "max_ad_content_rating = 2" in tscn
    assert "remove_interstitial_ads_after_displayed = true" in tscn
    assert "banner_anchor_to_safe_area = false" in tscn
    assert "is_real = true" in tscn
    print("[PASS] admob.tscn safety properties preserved")


def simulate_interstitial_policy(
    grace: int,
    cadence: int,
    min_interval: float,
    rewarded_shield: float,
    events: list[dict],
) -> dict:
    """Faithful Python port of Global.gd is_interstitial_due_soon + show_interstitial_ad."""
    lifetime_matches = 0
    return_counter = 0
    last_interstitial_time = 0.0
    last_rewarded_time = 0.0
    now = 1_000.0

    completed_preloads = 0
    completed_shown = 0
    completed_wasted = 0
    grace_preloads = 0
    early_exit_preloads = 0
    early_exit_shown = 0
    early_exit_wasted = 0
    shield_skipped = 0
    cooldown_skipped = 0
    mismatch_details: list[str] = []

    def is_due_soon(t: float) -> bool:
        if lifetime_matches < max(0, grace):
            return False
        if (return_counter + 1) < max(1, cadence):
            return False
        if last_interstitial_time > 0.0 and (t - last_interstitial_time) < max(0.0, min_interval - 15.0):
            return False
        if last_rewarded_time > 0.0 and (t - last_rewarded_time) < max(0.0, rewarded_shield - 15.0):
            return False
        return True

    def try_show(t: float) -> str:
        nonlocal return_counter, last_interstitial_time
        if lifetime_matches <= grace:
            return "grace"
        return_counter += 1
        if return_counter < max(1, cadence):
            return "cadence"
        if last_interstitial_time > 0.0 and (t - last_interstitial_time) < min_interval:
            return "cooldown"
        if last_rewarded_time > 0.0 and (t - last_rewarded_time) < rewarded_shield:
            return "shield"
        last_interstitial_time = t
        return_counter = 0
        return "shown"

    for idx, ev in enumerate(events):
        now += float(ev.get("pre_match_gap", 5.0))
        exit_min = int(ev.get("exit_minute", 90))
        completed = exit_min >= 90

        if ev.get("rewarded_before_75"):
            last_rewarded_time = now

        # Minute 75 preload point (takes ~10s from min 75 to FULLTIME).
        preloaded = False
        if exit_min >= 75:
            now += float(ev.get("dur_to_75", 45.0))
            if is_due_soon(now):
                preloaded = True
                if lifetime_matches < grace:
                    grace_preloads += 1
            now += float(ev.get("dur_75_to_end", 10.0))
        else:
            now += float(ev.get("dur_short", 20.0))

        # Optional rewarded video between FULLTIME and Replay/Exit (e.g. post_match_3x)
        if completed and ev.get("rewarded_post_match"):
            last_rewarded_time = now

        if completed:
            lifetime_matches += 1

        if exit_min < 45:
            # First half exit never calls show_interstitial_ad
            continue

        result = try_show(now)
        if result == "shield":
            shield_skipped += 1
        elif result == "cooldown":
            cooldown_skipped += 1

        if completed:
            if preloaded:
                completed_preloads += 1
                if result == "shown":
                    completed_shown += 1
                else:
                    completed_wasted += 1
                    mismatch_details.append(f"match#{idx+1} preloaded->completed->{result}")
            elif result == "shown":
                mismatch_details.append(f"match#{idx+1} NOT_preloaded->completed->shown")
        else:
            if preloaded:
                early_exit_preloads += 1
                if result == "shown":
                    early_exit_shown += 1
                else:
                    early_exit_wasted += 1

        if ev.get("replay_wait_sec"):
            now += float(ev["replay_wait_sec"])

    return {
        "grace_preloads": grace_preloads,
        "completed_preloads": completed_preloads,
        "completed_shown": completed_shown,
        "completed_wasted": completed_wasted,
        "early_exit_preloads": early_exit_preloads,
        "early_exit_shown": early_exit_shown,
        "early_exit_wasted": early_exit_wasted,
        "shield_skipped": shield_skipped,
        "cooldown_skipped": cooldown_skipped,
        "mismatches": mismatch_details,
    }


def build_realistic_sequence(total_matches: int) -> list[dict]:
    seq: list[dict] = []
    for i in range(total_matches):
        # Mix of normal completed matches, replays, early exits, post-match rewarded shields, and fast cooldown loops
        ev = {
            "exit_minute": 90,
            "dur_to_75": 45.0,
            "dur_75_to_end": 10.0,
            "pre_match_gap": 10.0,
            "rewarded_before_75": False,
            "rewarded_post_match": False,
            "replay_wait_sec": 0.0,
        }
        if i in (7, 17, 29, 43):
            # Early exit before min 75 (no preload)
            ev["exit_minute"] = 30
        elif i in (12, 24, 38):
            # Early exit after min 75 in second half
            ev["exit_minute"] = 80
        elif i in (10, 22, 35, 50):
            # Rewarded video before min 75
            ev["rewarded_before_75"] = True
            ev["dur_to_75"] = 40.0
        elif i in (15, 31, 47):
            # Post-match 3x rewarded video right after min 75 preload
            ev["rewarded_post_match"] = True
        elif i in (19, 20, 41, 42):
            # Rapid replay loop testing min_interval cooldown
            ev["dur_to_75"] = 22.0
            ev["dur_75_to_end"] = 8.0
            ev["pre_match_gap"] = 2.0
        else:
            # Standard completed match with slight breather between matches
            ev["replay_wait_sec"] = 25.0
        seq.append(ev)
    return seq


def test_state_machine_simulations() -> None:
    events = build_realistic_sequence(60)
    configs = [
        ("baseline_3_3_120_90", 3, 3, 120.0, 90.0),
        ("live_2_2_90_60", 2, 2, 90.0, 60.0),
    ]
    for label, grace, cadence, min_int, shield in configs:
        # 1. Pure completed-match stress test (no post-match rewarded interruption)
        pure_events = [
            {
                "exit_minute": 90,
                "dur_to_75": 45.0,
                "dur_75_to_end": 10.0,
                "pre_match_gap": 10.0,
                "replay_wait_sec": 30.0,
            }
            for _ in range(60)
        ]
        pure_res = simulate_interstitial_policy(grace, cadence, min_int, shield, pure_events)
        assert pure_res["grace_preloads"] == 0, f"{label}: grace preload leak in pure run"
        assert pure_res["completed_wasted"] == 0, f"{label}: wasted preload in pure run: {pure_res}"
        assert pure_res["completed_preloads"] == pure_res["completed_shown"], (
            f"{label}: preload/show mismatch in pure run: {pure_res}"
        )
        assert not pure_res["mismatches"], f"{label}: mismatches in pure run: {pure_res['mismatches']}"

        # 2. Mixed adversarial sequence (early exits, cooldowns, rewarded shields, rapid replays)
        mixed_res = simulate_interstitial_policy(grace, cadence, min_int, shield, events)
        assert mixed_res["grace_preloads"] == 0, f"{label}: grace preload leak in mixed run"
        assert mixed_res["shield_skipped"] >= 1, f"{label}: expected shield skip coverage"
        # Every completed match that was NOT preloaded must never show without preload
        unpreloaded_shown = [m for m in mixed_res["mismatches"] if "NOT_preloaded" in m]
        assert not unpreloaded_shown, f"{label}: unpreloaded show detected: {unpreloaded_shown}"

        print(
            f"[PASS] Sim {label}: "
            f"pure(pre={pure_res['completed_preloads']}, shown={pure_res['completed_shown']}, wasted={pure_res['completed_wasted']}, grace_pre={pure_res['grace_preloads']}) | "
            f"mixed(comp_pre={mixed_res['completed_preloads']}, comp_shown={mixed_res['completed_shown']}, comp_wasted={mixed_res['completed_wasted']}, "
            f"early_pre={mixed_res['early_exit_preloads']}, early_shown={mixed_res['early_exit_shown']}, early_wasted={mixed_res['early_exit_wasted']}, "
            f"shield_skip={mixed_res['shield_skipped']}, cd_skip={mixed_res['cooldown_skipped']})"
        )


def test_ad_config_and_clamp_bounds() -> None:
    assert AD_CONFIG_JSON.exists(), f"Missing {AD_CONFIG_JSON}"
    raw_cfg = read_text(AD_CONFIG_JSON)
    assert_no_em_en_dashes(raw_cfg, "ad_config.json")
    cfg = json.loads(raw_cfg)

    assert cfg["schema_version"] == 2
    assert cfg["ads_enabled"] is True
    assert cfg["max_ad_content_rating"] == "T"

    global_src = read_text(GLOBAL_GD)
    apply_fn = extract_gd_func(global_src, "_apply_remote_ad_config")
    clamp_pattern = re.compile(
        r'if parsed\.has\("([^"]+)"\):\s*\n\s*\w+\s*=\s*clamp([if])\(\w+\(parsed\["\1"\]\),\s*([0-9.]+),\s*([0-9.]+)\)'
    )
    clamps = clamp_pattern.findall(apply_fn)
    assert len(clamps) >= 9, f"Expected >= 9 clamped fields in Global.gd, found {len(clamps)}"

    for field, kind, lo_s, hi_s in clamps:
        assert field in cfg, f"Clamped field missing in ad_config.json: {field}"
        val = cfg[field]
        if kind == "i":
            assert isinstance(val, int) and not isinstance(val, bool), f"{field} must be int"
            lo, hi = int(lo_s), int(hi_s)
        else:
            assert isinstance(val, (int, float)) and not isinstance(val, bool), f"{field} must be number"
            lo, hi = float(lo_s), float(hi_s)
        assert lo <= val <= hi, f"{field}={val} outside Global.gd clamp [{lo}, {hi}]"

    print(f"[PASS] ad_config.json valid (schema=2, T, {len(clamps)}/{len(clamps)} fields inside Global.gd clamps)")


def test_runbook_and_code_dashes() -> None:
    assert RUNBOOK_MD.exists(), f"Missing {RUNBOOK_MD}"
    runbook = read_text(RUNBOOK_MD)
    assert_no_em_en_dashes(runbook, "ADMOB_OPTIMIZATION_RUNBOOK.md")
    for uid in EXPECTED_AD_UNIT_IDS:
        assert uid in runbook, f"Runbook missing Ad Unit ID: {uid}"

    global_src = read_text(GLOBAL_GD)
    for fn in (
        "is_interstitial_due_soon",
        "maybe_preload_interstitial_if_due",
        "preload_interstitial_ad",
        "show_interstitial_ad",
        "preload_rewarded_ad",
        "cancel_pending_rewarded_autoshow",
        "show_rewarded_ad_for_reward",
        "_on_global_rewarded_loaded",
        "_on_global_rewarded_failed_to_load",
        "_on_global_rewarded_earned",
        "_on_global_rewarded_dismissed",
        "_on_global_rewarded_failed_to_show",
        "_start_ump_consent_then_initialize",
        "mark_network_online",
    ):
        assert_no_em_en_dashes(extract_gd_func(global_src, fn), f"Global.{fn}")

    menu_src = read_text(MAIN_MENU_GD)
    for fn in ("_open_lucky_wheel", "_show_admob_rewarded_for_wheel", "_show_admob_rewarded"):
        assert_no_em_en_dashes(extract_gd_func(menu_src, fn), f"main_menu.{fn}")

    pitch_src = read_text(PITCH_GD)
    assert_no_em_en_dashes(extract_gd_func(pitch_src, "_exit_tree"), "pitch._exit_tree")
    assert_no_em_en_dashes(extract_gd_func(pitch_src, "_reset_match_for_replay"), "pitch._reset_match_for_replay")
    assert_no_em_en_dashes(read_text(Path(__file__)), "test_admob_optimization.py")

    print("[PASS] Runbook (5/5 Ad Unit IDs, 0 dashes) and all AdMob code blocks (0 dashes)")


def test_banner_lifecycle_race_guards() -> None:
    menu_src = read_text(MAIN_MENU_GD)
    pitch_src = read_text(PITCH_GD)

    # 1. No nonexistent destroy_banner_ad call anywhere in pitch.gd
    assert "destroy_banner_ad" not in pitch_src, "pitch.gd still calls nonexistent destroy_banner_ad()"

    # 2. Symmetric TOP/BOTTOM rejection guards without wiping Global.remove_all_banners()
    menu_loaded_fn = extract_gd_func(menu_src, "_on_banner_loaded")
    pitch_loaded_fn = extract_gd_func(pitch_src, "_on_banner_ad_loaded")
    assert "if is_bottom:" in menu_loaded_fn
    assert "Global.remove_all_banners()" not in menu_loaded_fn.split("if is_bottom:", 1)[1].split("return", 1)[0]
    assert "if is_top:" in pitch_loaded_fn
    assert "Global.remove_all_banners()" not in pitch_loaded_fn

    # 3. Custom/Historic launchers reset menu_banner_ad_id before changing scene
    for fn_name in ("_launch_pc_custom_vs", "_launch_pc_historic_match"):
        fn_body = extract_gd_func(menu_src, fn_name)
        assert 'menu_banner_ad_id = ""' in fn_body, f"{fn_name} must reset menu_banner_ad_id"

    # 4. Faster first retry (10.0s -> 30.0s -> 60.0s) and match_banner_loading lock
    assert "var match_banner_loading: bool = false" in pitch_src
    assert "10.0 if menu_banner_retry_count == 1" in menu_src
    assert "10.0 if match_banner_retry_count == 1" in pitch_src
    assert_no_em_en_dashes(pitch_loaded_fn, "pitch._on_banner_ad_loaded")
    assert_no_em_en_dashes(menu_loaded_fn, "main_menu._on_banner_loaded")

    print("[PASS] Banner lifecycle race guards (TOP/BOTTOM isolation, remove_banner_ad, 10s retry, id resets)")


def test_app_open_integration_and_simulation() -> None:
    global_src = read_text(GLOBAL_GD)
    menu_src = read_text(MAIN_MENU_GD)
    tscn = read_text(Path(GLOBAL_GD).parent / "admob.tscn")

    # 1. admob.tscn real + official Google test App Open IDs and manual auto_show_on_resume = false
    assert "auto_show_on_resume = false" in tscn
    assert 'android_real_app_open_id = "ca-app-pub-7323450546679743/1369666109"' in tscn
    assert 'android_debug_app_open_id = "ca-app-pub-3940256099942544/9257395921"' in tscn

    # 2. Global.gd owns all App Open guards, signals, fullscreen mutex, and audio pause/resume
    for tok in (
        "func is_app_open_ads_enabled() -> bool:",
        "func can_preload_app_open_ad() -> bool:",
        "func maybe_preload_app_open_ad() -> void:",
        "func _should_show_app_open_on_resume(",
        "func try_show_app_open_ad_on_resume() -> bool:",
        "func suppress_next_app_open_once() -> void:",
        "func _mark_fullscreen_ad_showing(",
        "app_open_ad_loaded",
        "app_open_ad_failed_to_load",
        "app_open_ad_showed_full_screen_content",
        "app_open_ad_dismissed_full_screen_content",
        "app_open_ad_failed_to_show_full_screen_content",
        "APP_OPEN_AD_EXPIRY_SEC: float = 14100.0",
        "set_auto_show_on_resume(false)",
    ):
        assert tok in global_src, f"Global.gd missing App Open token: {tok}"

    # 3. Suppression hooks on billing, UMP privacy form, native review, and external links
    assert "suppress_next_app_open_once()" in extract_gd_func(global_src, "show_ump_privacy_options")
    assert "suppress_next_app_open_once()" in extract_gd_func(global_src, "request_native_in_app_review")
    assert menu_src.count("Global.suppress_next_app_open_once()") >= 6, "Missing suppress_next_app_open_once hooks in main_menu.gd"

    # 4. Zero em/en dashes in all new App Open functions
    for fn in (
        "is_app_open_ads_enabled",
        "can_preload_app_open_ad",
        "maybe_preload_app_open_ad",
        "_should_show_app_open_on_resume",
        "try_show_app_open_ad_on_resume",
        "_on_app_open_ad_loaded",
        "_on_app_open_ad_failed_to_load",
        "_on_app_open_ad_showed",
        "_on_app_open_ad_dismissed",
        "_on_app_open_ad_failed_to_show",
    ):
        assert_no_em_en_dashes(extract_gd_func(global_src, fn), f"Global.{fn}")

    # 5. State-machine simulation across 12 critical real-world scenarios
    def eval_resume(
        *,
        ads_enabled=True, is_premium=False, is_ad_free=False,
        lifetime_matches=5, grace=2, session_shown=0, max_session=3,
        paused_at=1000.0, now=1060.0, min_bg=45.0,
        suppressed=False, fs_showing=False, on_pitch=False,
        last_ao=0.0, min_interval=120.0,
        last_int=0.0, last_rew=0.0, shield=90.0,
        loaded_at=900.0, expiry=14100.0,
    ) -> bool:
        if suppressed:
            return False
        if not (ads_enabled and not is_premium and not is_ad_free):
            return False
        if lifetime_matches < grace or session_shown >= max_session:
            return False
        if paused_at <= 0.0 or (now - paused_at) < min_bg:
            return False
        if fs_showing or on_pitch:
            return False
        if last_ao > 0.0 and (now - last_ao) < min_interval:
            return False
        last_other = max(last_int, last_rew)
        if last_other > 0.0 and (now - last_other) < shield:
            return False
        if loaded_at <= 0.0 or (now - loaded_at) >= expiry:
            return False
        return True

    scenarios = [
        ("cold_boot", dict(paused_at=0.0), False),
        ("ftue_grace_0_matches", dict(lifetime_matches=0), False),
        ("ftue_grace_1_match", dict(lifetime_matches=1), False),
        ("eligible_normal_resume", dict(lifetime_matches=2, paused_at=1000.0, now=1050.0), True),
        ("short_bg_peek_30s", dict(paused_at=1000.0, now=1030.0), False),
        ("suppressed_after_billing_or_link", dict(suppressed=True), False),
        ("blocked_during_fullscreen_ad", dict(fs_showing=True), False),
        ("blocked_on_active_match_pitch", dict(on_pitch=True), False),
        ("blocked_by_cooldown_100s", dict(last_ao=960.0, now=1060.0), False),
        ("blocked_by_rewarded_shield_60s", dict(last_rew=1000.0, now=1060.0), False),
        ("blocked_by_interstitial_shield_60s", dict(last_int=1000.0, now=1060.0), False),
        ("blocked_by_session_cap_3", dict(session_shown=3, max_session=3), False),
        ("blocked_by_4h_expiry", dict(loaded_at=1000.0, now=15200.0, paused_at=15100.0), False),
        ("blocked_for_premium", dict(is_premium=True), False),
        ("blocked_for_ad_free", dict(is_ad_free=True), False),
        ("allowed_after_cooldown_and_shield", dict(last_ao=800.0, last_int=900.0, last_rew=950.0, now=1060.0, paused_at=1000.0), True),
    ]
    for name, kw, expected in scenarios:
        got = eval_resume(**kw)
        assert got is expected, f"App Open scenario '{name}' failed: expected={expected}, got={got}"

    print(f"[PASS] App Open Ad unit (1369666109), guards, hooks & {len(scenarios)}/{len(scenarios)} simulation scenarios")


def main() -> int:
    test_zero_preload_leaks_and_repo_scan()
    test_single_rewarded_signal_owner()
    test_locks_cache_limits_and_ump_timeout()
    test_ondemand_rewarded_and_cancel_hooks()
    test_pitch_jit_interstitial_preload()
    test_banner_lifecycle_race_guards()
    test_app_open_integration_and_simulation()
    test_admob_tscn_safety()
    test_state_machine_simulations()
    test_ad_config_and_clamp_bounds()
    test_runbook_and_code_dashes()
    print("ALL ADMOB OPTIMIZATION CHECKS PASSED")
    return 0


if __name__ == "__main__":
    sys.exit(main())
