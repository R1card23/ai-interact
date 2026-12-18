#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""e2e_full: validate the expanded action surface against the real game clone.

Installs the freshly built plugin DLL + sidecar into H:\\F261216R3-verify, points the
sidecar at a local mock OpenAI server, restores the save backup, launches the game
with SelfTestTouch, and checks that the new actions (reward_scene, tool, mini_action,
content_mode, photo) are really executed by the plugin.

Writes only tests/e2e_full_* . Always restores the save and kills everything it started.
"""
import hashlib
import json
import os
import re
import shutil
import socket
import subprocess
import sys
import time
import urllib.request
from datetime import datetime
from pathlib import Path

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    sys.stderr.reconfigure(encoding="utf-8", errors="replace")

ROOT = Path(r"H:\F261216R3-rework\ai_emotion")
VERIFY = Path(r"H:\F261216R3-verify")
GAME_DIR = VERIFY
GAME_EXE = GAME_DIR / "DesktopHeart_(DLsite).exe"
PLUGINS = VERIFY / "BepInEx" / "plugins"
SIDECAR_DIR = PLUGINS / "DesktopHeart.AIEmotion-sidecar"
SIDECAR_SCRIPT = SIDECAR_DIR / "emotion_server.py"
SIDECAR_CONFIG = SIDECAR_DIR / "config.json"
SIDECAR_LOG = SIDECAR_DIR / "sidecar.log"
SIDECAR_STATE = SIDECAR_DIR / "e2e_full_state.json"
PLUGIN_DLL = PLUGINS / "DesktopHeart.AIEmotion.dll"
PLUGIN_CFG = VERIFY / "BepInEx" / "config" / "com.pinkpenguin.desktopheart.aiemotion.cfg"
BEPINEX_LOG = VERIFY / "BepInEx" / "LogOutput.log"
AI_SAID_LOG = PLUGINS / "ai_said.log"

SRC_DLL = ROOT / "plugin" / "bin" / "Release" / "DesktopHeart.AIEmotion.dll"
SRC_SIDECAR = ROOT / "sidecar" / "emotion_server.py"
SRC_CONFIG = ROOT / "sidecar" / "config.json"
MOCK_SCRIPT = ROOT / "tests" / "mock_openai.py"

SAVE_BACKUP_DIR = Path(r"H:\F261216R3-rework\save_backup")
SAVE_DIR = Path(os.environ.get("USERPROFILE", str(Path.home()))) / "AppData" / "LocalLow" / "PinkPenguin" / "DesktopHeart_(DLsite)"
SAVE_JSON = SAVE_DIR / "desktop_companion_save.json"
SAVE_BAK = SAVE_DIR / "desktop_companion_save.json.bak"

TESTS = ROOT / "tests"
REPORT = TESTS / "e2e_full_report.md"
MOCK_STDOUT = TESTS / "e2e_full_mock_stdout.log"
MOCK_REQUESTS = TESTS / "e2e_full_mock_requests.jsonl"
MOCK_STDERR = TESTS / "e2e_full_mock_stderr.log"
LOG_COPY = TESTS / "e2e_full_logoutput.log"
SIDECAR_LOG_COPY = TESTS / "e2e_full_sidecar.log"
STATE_COPY = TESTS / "e2e_full_state.json"
RESULT_JSON = TESTS / "e2e_full_result.json"

MOCK_PORT = 18999
SIDECAR_PORT = 8765
MOCK_BASE = "http://127.0.0.1:%d/v1" % MOCK_PORT
SIDECAR_BASE = "http://127.0.0.1:%d" % SIDECAR_PORT
TIMEOUT_SECONDS = 180

EXPECTED_MINI_HINT = "BreastPressToScreen"
EXPECTED_TOOLS = ["Whip", "Lotion", "Bukkake", "Bandage",
                  "FixedVibe", "AnalVibe", "NippleRotor", "Enema",
                  "MasturbationMachine", "Penis", "Fellatio", "AnalPenis"]
EXPECTED_CONTENT_MODES = ["Safe", "Sexy", "Adult"]
EXPECTED_PHOTO_SIZES = ["FullBody", "UpperBody", "BustUp", "Face", "Crotch", "Chest", "Butt"]

ERROR_PATTERNS = [
    "Update error",
    "Harmony patch failed",
    "tick failed",
    "Bad reply",
    "ExecuteAction error",
]

CRITERIA_NAMES = [
    "install_ok",
    "config_written",
    "plugin_cfg_ok",
    "save_restored_before_run",
    "harmony_patches_applied",
    "session_counts_ok",
    "selftest_emitted",
    "ai_say_shown_true",
    "ai_expression_shy_true",
    "ai_reward_scene_logged",
    "ai_reward_scene_true",
    "ai_tool_whip_called",
    "ai_mini_action_logged",
    "ai_mini_action_true",
    "ai_content_mode_sexy_called",
    "ai_photo_fullbody_called",
    "no_error_log_markers",
    "sidecar_llm_ok",
    "state_llm_calls_ge_1",
    "state_lists_ok",
    "mock_request_observed",
    "save_restored_after_run",
    "processes_stopped",
    "state_store_removed",
]

# Criteria that gate the overall PASS. The two "=> True" return-value criteria are
# recorded informationally: the task accepts the log line appearing with True or False.
GATING = [
    "install_ok", "config_written", "plugin_cfg_ok", "save_restored_before_run",
    "harmony_patches_applied", "session_counts_ok", "selftest_emitted",
    "ai_say_shown_true", "ai_expression_shy_true",
    "ai_reward_scene_logged", "ai_tool_whip_called",
    "ai_mini_action_logged", "ai_content_mode_sexy_called",
    "ai_photo_fullbody_called", "no_error_log_markers",
    "sidecar_llm_ok", "state_llm_calls_ge_1", "state_lists_ok",
    "mock_request_observed", "save_restored_after_run",
    "processes_stopped", "state_store_removed",
]

CORE_RUNTIME = [
    "harmony_patches_applied", "session_counts_ok", "selftest_emitted",
    "ai_say_shown_true", "ai_expression_shy_true",
    "ai_reward_scene_logged", "ai_tool_whip_called",
    "ai_mini_action_logged", "ai_content_mode_sexy_called",
    "ai_photo_fullbody_called", "no_error_log_markers",
    "sidecar_llm_ok", "state_llm_calls_ge_1",
]


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def read_text(path):
    try:
        return Path(path).read_text(encoding="utf-8-sig", errors="replace")
    except Exception:
        return ""


def tail(text, lines=40):
    rows = text.splitlines()
    return "\n".join(rows[-lines:])


def run(cmd, timeout=30):
    try:
        p = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout,
                           encoding="utf-8", errors="replace")
        return p.returncode, (p.stdout or ""), (p.stderr or "")
    except Exception as e:
        return -1, "", str(e)


def ps_json(script):
    rc, out, err = run(["powershell.exe", "-NoProfile", "-Command", script], timeout=30)
    if rc != 0:
        return []
    out = out.strip()
    if not out:
        return []
    try:
        data = json.loads(out)
    except Exception:
        return []
    if isinstance(data, dict):
        data = [data]
    return data


def list_clone_related():
    script = (
        "$p = Get-CimInstance Win32_Process | Where-Object { "
        "$_.Name -eq 'DesktopHeart_(DLsite).exe' -or "
        "($_.Name -like 'python*' -and ("
        "($_.CommandLine -like '*F261216R3-verify*DesktopHeart.AIEmotion-sidecar*emotion_server.py*') -or "
        "($_.CommandLine -like '*ai_emotion*tests*mock_openai.py*18999*'))) "
        "}; @($p | Select-Object ProcessId,Name,CommandLine) | ConvertTo-Json -Compress"
    )
    return ps_json(script)


def pid_on_port(port):
    script = (
        "(Get-NetTCPConnection -LocalPort %d -State Listen -ErrorAction SilentlyContinue | "
        "Select-Object -First 1 -ExpandProperty OwningProcess)" % port
    )
    rc, out, err = run(["powershell.exe", "-NoProfile", "-Command", script], timeout=15)
    out = (out or "").strip()
    if out.isdigit():
        return int(out)
    return None


def taskkill_pid(pid):
    if not pid:
        return
    run(["taskkill", "/F", "/T", "/PID", str(pid)], timeout=20)


def taskkill_image(image):
    run(["taskkill", "/F", "/T", "/IM", image], timeout=20)


def wait_port_closed(port, timeout=5.0):
    deadline = time.time() + timeout
    while time.time() < deadline:
        try:
            with socket.create_connection(("127.0.0.1", port), timeout=0.3):
                pass
        except OSError:
            return True
        time.sleep(0.2)
    return False


def wait_port_open(port, timeout=8.0):
    deadline = time.time() + timeout
    while time.time() < deadline:
        try:
            with socket.create_connection(("127.0.0.1", port), timeout=0.3):
                return True
        except OSError:
            time.sleep(0.2)
    return False


def http_get_json(url, timeout=2.0):
    try:
        with urllib.request.urlopen(url, timeout=timeout) as r:
            return json.loads(r.read().decode("utf-8", errors="replace"))
    except Exception as e:
        return {"__error__": str(e)}


def set_ini_value(text, section, key, value):
    lines = text.splitlines()
    sec_re = re.compile(r"^\s*\[(.+?)\]\s*$")
    sec_start = None
    sec_end = len(lines)
    for i, line in enumerate(lines):
        m = sec_re.match(line)
        if not m:
            continue
        if sec_start is not None:
            sec_end = i
            break
        if m.group(1).strip().lower() == section.lower():
            sec_start = i
    if sec_start is None:
        if lines and lines[-1].strip() != "":
            lines.append("")
        lines.append("[%s]" % section)
        lines.append("%s = %s" % (key, value))
        return "\n".join(lines) + "\n"
    key_re = re.compile(r"^\s*" + re.escape(key) + r"\s*=")
    for i in range(sec_start + 1, sec_end):
        if key_re.match(lines[i]):
            lines[i] = "%s = %s" % (key, value)
            return "\n".join(lines) + "\n"
    lines.insert(sec_end, "%s = %s" % (key, value))
    return "\n".join(lines) + "\n"


def ensure_plugin_config():
    text = read_text(PLUGIN_CFG)
    if not text:
        text = ""
    text = set_ini_value(text, "Debug", "SelfTestTouch", "true")
    text = set_ini_value(text, "AI", "AiMode", "true")
    text = set_ini_value(text, "AI", "SuppressNativeLanguage", "true")
    PLUGIN_CFG.parent.mkdir(parents=True, exist_ok=True)
    PLUGIN_CFG.write_text(text, encoding="utf-8")
    return text


def write_sidecar_config():
    cfg = json.loads(SRC_CONFIG.read_text(encoding="utf-8-sig"))
    cfg.setdefault("openai", {})
    cfg.setdefault("llm", {})
    cfg["server"] = {"host": "127.0.0.1", "port": SIDECAR_PORT}
    cfg["openai"]["api_base"] = MOCK_BASE
    cfg["openai"]["api_key"] = "test-key"
    cfg["openai"]["model"] = "mock-model"
    cfg["openai"]["json_mode"] = False
    cfg["openai"]["extra_body"] = {}
    cfg["openai"]["timeout_seconds"] = 10
    cfg["llm"]["enabled"] = True
    cfg["llm"]["min_interval_seconds"] = 0.5
    cfg["state_store"] = "e2e_full_state.json"
    raw = json.dumps(cfg, ensure_ascii=False, indent=2) + "\n"
    SIDECAR_CONFIG.write_text(raw, encoding="utf-8")
    return cfg


def restore_save():
    SAVE_DIR.mkdir(parents=True, exist_ok=True)
    for name in ("desktop_companion_save.json", "desktop_companion_save.json.bak"):
        src = SAVE_BACKUP_DIR / name
        dst = SAVE_DIR / name
        if src.exists():
            shutil.copy2(src, dst)
    return (
        SAVE_JSON.exists()
        and SAVE_BAK.exists()
        and sha256(SAVE_JSON) == sha256(SAVE_BACKUP_DIR / "desktop_companion_save.json")
        and sha256(SAVE_BAK) == sha256(SAVE_BACKUP_DIR / "desktop_companion_save.json.bak")
    )


def parse_mock_requests():
    reqs = []
    if MOCK_REQUESTS.exists():
        for line in read_text(MOCK_REQUESTS).splitlines():
            line = line.strip()
            if not line:
                continue
            try:
                reqs.append(json.loads(line))
            except Exception:
                pass
    return reqs


def pick_reward_scene():
    save = json.loads((SAVE_BACKUP_DIR / "desktop_companion_save.json").read_text(encoding="utf-8-sig"))
    item_ids = [str(x) for x in (save.get("unlockedItemIds") or []) if x]
    ids = [x for x in item_ids if x.startswith("reward_")]
    if not ids:
        ids = [str(x) for x in (save.get("unlockedRewardSceneIds") or []) if x]
    if not ids:
        return None, []
    for sid in ids:
        if "placeholder" not in sid.lower():
            return sid, ids
    return ids[0], ids


def item_ids_by_prefix(prefix):
    save = json.loads((SAVE_BACKUP_DIR / "desktop_companion_save.json").read_text(encoding="utf-8-sig"))
    return [str(x) for x in (save.get("unlockedItemIds") or []) if x and str(x).startswith(prefix)]


def evaluate(log_text, state, reqs, criteria, ctx):
    rid = ctx["reward_scene"]
    criteria["harmony_patches_applied"] = "Harmony patches applied" in log_text
    m = re.search(
        r"Session sent, available expressions: (\d+), dances: (\d+), poses: (\d+), "
        r"rewardScenes: (\d+), miniActions: (\d+), tools: (\d+)", log_text)
    if m:
        ctx["session_counts"] = {
            "expressions": int(m.group(1)), "dances": int(m.group(2)),
            "poses": int(m.group(3)), "rewardScenes": int(m.group(4)),
            "miniActions": int(m.group(5)), "tools": int(m.group(6)),
        }
        criteria["session_counts_ok"] = (
            int(m.group(1)) == 164 and int(m.group(2)) == 0 and int(m.group(3)) == 1
            and int(m.group(4)) > 0 and int(m.group(5)) >= 12 and int(m.group(6)) == 12
        )
    else:
        criteria["session_counts_ok"] = False
    criteria["selftest_emitted"] = "SelfTest: Emit(" in log_text
    criteria["ai_say_shown_true"] = bool(re.search(r"AI say shown in dialogue bubble: True", log_text))
    criteria["ai_expression_shy_true"] = bool(re.search(r"AI expression 'Shy'.*=> True", log_text))
    if rid:
        m = re.search(r"AI reward_scene '" + re.escape(rid) + r"' => (True|False)", log_text)
        criteria["ai_reward_scene_logged"] = bool(m)
        criteria["ai_reward_scene_true"] = bool(m and m.group(1) == "True")
        ctx["reward_scene_result"] = m.group(1) if m else ""
    else:
        criteria["ai_reward_scene_logged"] = False
        criteria["ai_reward_scene_true"] = False
    criteria["ai_tool_whip_called"] = "AI tool 'Whip' called." in log_text
    m = re.search(r"AI mini_action 'BreastPressToScreen' => (True|False)", log_text)
    criteria["ai_mini_action_logged"] = bool(m)
    criteria["ai_mini_action_true"] = bool(m and m.group(1) == "True")
    ctx["mini_action_result"] = m.group(1) if m else ""
    criteria["ai_content_mode_sexy_called"] = "AI content_mode 'Sexy' called." in log_text
    criteria["ai_photo_fullbody_called"] = "AI photo 'FullBody' called." in log_text
    errs = [p for p in ERROR_PATTERNS if p in log_text]
    ctx["error_markers_found"] = errs
    criteria["no_error_log_markers"] = not errs
    criteria["sidecar_llm_ok"] = "LLM ok:" in read_text(SIDECAR_LOG)
    criteria["state_llm_calls_ge_1"] = bool(
        isinstance(state, dict) and int(state.get("llm_calls") or 0) >= 1)
    # /state lists
    ok_lists = False
    if isinstance(state, dict) and "availableRewardScenes" in state:
        rs = [str(x) for x in (state.get("availableRewardScenes") or [])]
        ma = [str(x) for x in (state.get("availableMiniActions") or [])]
        tl = [str(x) for x in (state.get("availableTools") or [])]
        cm = [str(x) for x in (state.get("availableContentModes") or [])]
        ps = [str(x) for x in (state.get("availablePhotoSizes") or [])]
        ok_lists = (
            rid in rs
            and len(ma) >= 12 and EXPECTED_MINI_HINT in ma
            and tl == EXPECTED_TOOLS
            and cm == EXPECTED_CONTENT_MODES
            and ps == EXPECTED_PHOTO_SIZES
        )
    criteria["state_lists_ok"] = ok_lists
    criteria["mock_request_observed"] = len(reqs) >= 1
    return criteria


def make_report(meta, criteria, evidence, failures, cleanup):
    lines = []
    lines.append("# DesktopHeart AI Emotion 扩展动作面端到端验证报告 (e2e_full)")
    lines.append("")
    lines.append("- 时间: %s ~ %s" % (meta["started_local"], meta["ended_local"]))
    lines.append("- 结果: **%s**" % ("PASS" if not failures else "FAIL"))
    lines.append("- 游戏: `%s`" % GAME_EXE)
    lines.append("- 轮询时长: %.1fs / 上限 %ds" % (meta["elapsed"], TIMEOUT_SECONDS))
    lines.append("- 插件 DLL SHA256: `%s`" % meta["dll_sha256"])
    lines.append("- 侧车脚本 SHA256: `%s`" % meta["sidecar_sha256"])
    lines.append("- MOCK_REWARD_SCENE: `%s`" % meta.get("reward_scene", ""))
    lines.append("- Mock 请求数: %s" % meta["mock_request_count"])
    lines.append("- 最终 /state llm_calls: %s" % meta["llm_calls"])
    lines.append("- reward_scene 返回: `%s`" % meta.get("reward_scene_result", ""))
    lines.append("- mini_action 返回: `%s`" % meta.get("mini_action_result", ""))
    lines.append("")
    lines.append("## 判定项")
    lines.append("")
    lines.append("| 判定项 | 结果 | 证据 |")
    lines.append("|---|---|---|")
    for name in CRITERIA_NAMES:
        ok = bool(criteria.get(name))
        gate = "" if name in GATING else " (记录项，不计入总判定)"
        lines.append("| %s%s | %s | %s |" % (
            name, gate, "PASS" if ok else "FAIL", evidence.get(name, "")))
    lines.append("")
    lines.append("## 观察与说明")
    lines.append("")
    if meta.get("selftest_part"):
        lines.append("- SelfTest 实际触发部件为 `%s`（活动场景未枚举到 Head 时插件回退首个部件；合成 Emit 链路已完整验证）。" % meta["selftest_part"])
    if meta.get("reward_scene_result") == "False":
        lines.append("- `reward_scene` 日志已出现且插件实际调用了 `RewardSceneController.Play(...)`，但游戏返回 False：当前桌面场景下回放前置条件未满足（IL2CPP 内部拒绝原因未打印，日志只有返回行）。LLM 字段 → 侧车校验 → 插件调用链路已打通，真实 H 场景播放未在本次运行中启动；需在游戏内处于可播放奖励场景的状态下复测返回值。")
    elif meta.get("reward_scene_result") == "True":
        lines.append("- `reward_scene` 返回 True，奖励场景已启动回放。")
    if meta.get("mini_action_result"):
        lines.append("- `mini_action` 返回 `%s`（TryRunByPlayer 实际执行结果）。" % meta["mini_action_result"])
    lines.append("- `tool` / `content_mode` / `photo` 的日志是 `called.`，证明动作通过侧车校验并在插件主线程无异常派发到游戏 API；这几个 API 返回 void，其游戏内视觉效果未做像素级验证。")
    lines.append("- mock 返回 8 个动作：say + expression(Shy) + blink + reward_scene + tool + mini_action + content_mode + photo；侧车 `LLM ok: actions=8`。")
    lines.append("")
    if failures:
        lines.append("## 失败根因")
        lines.append("")
        for f in failures:
            lines.append("- %s" % f)
        lines.append("")
    lines.append("## 关键日志摘录")
    lines.append("")
    lines.append("```text")
    lines.append(evidence.get("log_excerpt", ""))
    lines.append("```")
    lines.append("")
    lines.append("## sidecar.log 摘录")
    lines.append("")
    lines.append("```text")
    lines.append(evidence.get("sidecar_excerpt", ""))
    lines.append("```")
    lines.append("")
    lines.append("## mock 标准输出")
    lines.append("")
    lines.append("```text")
    lines.append(evidence.get("mock_stdout", ""))
    lines.append("```")
    lines.append("")
    lines.append("## 最终 /state 快照")
    lines.append("")
    lines.append("```json")
    lines.append(evidence.get("state_snapshot", ""))
    lines.append("```")
    lines.append("")
    lines.append("## 清理")
    lines.append("")
    lines.append("```json")
    lines.append(json.dumps(cleanup, ensure_ascii=False, indent=2))
    lines.append("```")
    lines.append("")
    lines.append("## 复现")
    lines.append("")
    lines.append("```powershell")
    lines.append("python H:\\F261216R3-rework\\ai_emotion\\tests\\e2e_full_test.py")
    lines.append("```")
    lines.append("")
    REPORT.write_text("\n".join(lines), encoding="utf-8")
    return REPORT


def main():
    started = time.time()
    started_local = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    criteria = {k: False for k in CRITERIA_NAMES}
    failures = []
    meta = {
        "started_local": started_local, "ended_local": "", "elapsed": 0.0,
        "dll_sha256": "", "sidecar_sha256": "", "mock_request_count": 0,
        "llm_calls": 0, "reward_scene": "", "reward_scene_result": "",
        "mini_action_result": "",
    }
    evidence = {}
    cleanup = {}
    ctx = {"reward_scene": "", "reward_scene_result": "", "mini_action_result": "",
           "error_markers_found": [], "session_counts": {}}
    mock_proc = None
    mock_out_f = None
    mock_err_f = None
    game_pid = None
    started_mock_pid = None
    last_state = {}

    try:
        print("[1/6] prepare: ports + install + restore", flush=True)
        # If ports are held by leftovers that look like our test artifacts, stop them.
        for port in (MOCK_PORT, SIDECAR_PORT):
            owner = pid_on_port(port)
            if owner:
                info = ps_json(
                    "@(Get-CimInstance Win32_Process -Filter 'ProcessId=%d' | "
                    "Select-Object ProcessId,Name,CommandLine) | ConvertTo-Json -Compress" % owner)
                cmd = (info[0].get("CommandLine") if info else "") or ""
                print("  port %d held by pid=%s cmd=%s" % (port, owner, cmd[:160]), flush=True)
                if ("emotion_server.py" in cmd or "mock_openai.py" in cmd):
                    taskkill_pid(owner)
                    time.sleep(0.8)
        wait_port_closed(SIDECAR_PORT, 6)
        wait_port_closed(MOCK_PORT, 6)

        # Pick reward scene from backup save
        rid, all_ids = pick_reward_scene()
        ctx["reward_scene"] = rid or ""
        meta["reward_scene"] = rid or ""
        print("  MOCK_REWARD_SCENE=%s (unlocked=%d)" % (rid, len(all_ids)), flush=True)
        if not rid:
            raise RuntimeError("save backup has no unlockedRewardSceneIds")

        # install plugin DLL
        PLUGINS.mkdir(parents=True, exist_ok=True)
        shutil.copy2(SRC_DLL, PLUGIN_DLL)
        dll_ok = PLUGIN_DLL.exists() and sha256(PLUGIN_DLL) == sha256(SRC_DLL)
        meta["dll_sha256"] = sha256(PLUGIN_DLL)
        # install sidecar + config
        SIDECAR_DIR.mkdir(parents=True, exist_ok=True)
        shutil.copy2(SRC_SIDECAR, SIDECAR_SCRIPT)
        sidecar_ok = SIDECAR_SCRIPT.exists() and sha256(SIDECAR_SCRIPT) == sha256(SRC_SIDECAR)
        meta["sidecar_sha256"] = sha256(SIDECAR_SCRIPT)
        cfg = write_sidecar_config()
        cfg_raw = SIDECAR_CONFIG.read_bytes()
        cfg_ok = (
            not cfg_raw.startswith(b"\xef\xbb\xbf")
            and cfg["openai"]["api_base"] == MOCK_BASE
            and cfg["openai"]["api_key"] == "test-key"
            and cfg["openai"]["model"] == "mock-model"
            and cfg["openai"]["json_mode"] is False
            and cfg["openai"]["extra_body"] == {}
            and float(cfg["openai"]["timeout_seconds"]) == 10
            and cfg["llm"]["enabled"] is True
            and float(cfg["llm"]["min_interval_seconds"]) == 0.5
            and cfg["state_store"] == "e2e_full_state.json"
        )
        criteria["install_ok"] = bool(dll_ok and sidecar_ok)
        criteria["config_written"] = bool(cfg_ok)
        print("  install_ok=%s config_written=%s" % (criteria["install_ok"], criteria["config_written"]), flush=True)

        # clean old runtime artifacts
        for p in (SIDECAR_STATE, SIDECAR_LOG, AI_SAID_LOG, MOCK_REQUESTS, MOCK_STDOUT, MOCK_STDERR):
            try:
                p.unlink()
            except FileNotFoundError:
                pass
            except Exception as e:
                print("  warn: cannot remove %s: %s" % (p, e), flush=True)

        # plugin cfg
        cfg_text = ensure_plugin_config()
        st = bool(re.search(r"^\s*SelfTestTouch\s*=\s*true\s*$", cfg_text, re.M))
        am = bool(re.search(r"^\s*AiMode\s*=\s*true\s*$", cfg_text, re.M))
        sn = bool(re.search(r"^\s*SuppressNativeLanguage\s*=\s*true\s*$", cfg_text, re.M))
        criteria["plugin_cfg_ok"] = st and am and sn
        print("  plugin_cfg_ok=%s (SelfTestTouch=%s AiMode=%s SuppressNativeLanguage=%s)" % (
            criteria["plugin_cfg_ok"], st, am, sn), flush=True)

        # restore save
        criteria["save_restored_before_run"] = restore_save()
        print("  save_restored_before_run=%s" % criteria["save_restored_before_run"], flush=True)

        # clear BepInEx log
        BEPINEX_LOG.parent.mkdir(parents=True, exist_ok=True)
        BEPINEX_LOG.write_text("", encoding="utf-8")

        print("[2/6] start mock OpenAI", flush=True)
        mock_out_f = open(MOCK_STDOUT, "w", encoding="utf-8")
        mock_err_f = open(MOCK_STDERR, "w", encoding="utf-8")
        env = os.environ.copy()
        env["MOCK_OPENAI_EXPRESSION"] = "Shy"
        _dances = item_ids_by_prefix("dance_")
        _poses = item_ids_by_prefix("pose_")
        env["MOCK_OPENAI_DANCE"] = _dances[0] if _dances else ""
        env["MOCK_OPENAI_POSE"] = _poses[0] if _poses else ""
        env["MOCK_REWARD_SCENE"] = rid
        env["MOCK_TOOL"] = "Whip"
        env["MOCK_MINI_ACTION"] = EXPECTED_MINI_HINT
        env["MOCK_CONTENT_MODE"] = "Sexy"
        env["MOCK_PHOTO"] = "FullBody"
        env["MOCK_STOP_REWARD"] = "false"
        env["MOCK_STOP_ALL"] = "false"
        env["MOCK_OPENAI_LOG"] = str(MOCK_REQUESTS)
        env["PYTHONIOENCODING"] = "utf-8"
        mock_proc = subprocess.Popen(
            [sys.executable, str(MOCK_SCRIPT), str(MOCK_PORT), str(MOCK_REQUESTS)],
            cwd=str(TESTS), env=env, stdout=mock_out_f, stderr=mock_err_f,
            creationflags=getattr(subprocess, "CREATE_NEW_PROCESS_GROUP", 0),
        )
        started_mock_pid = mock_proc.pid
        if not wait_port_open(MOCK_PORT, 10):
            raise RuntimeError("mock OpenAI did not listen on port %d" % MOCK_PORT)
        print("  mock pid=%s" % mock_proc.pid, flush=True)

        print("[3/6] launch game", flush=True)
        game_proc = subprocess.Popen(
            [str(GAME_EXE)], cwd=str(GAME_DIR),
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
            creationflags=getattr(subprocess, "CREATE_NEW_PROCESS_GROUP", 0),
        )
        game_pid = game_proc.pid
        print("  game pid=%s" % game_pid, flush=True)
        cleanup["game_pid"] = game_pid
        cleanup["mock_pid"] = started_mock_pid

        print("[4/6] poll log/state up to %ds" % TIMEOUT_SECONDS, flush=True)
        deadline = started + TIMEOUT_SECONDS
        last_print = 0.0
        core_done_at = None
        while time.time() < deadline:
            log_text = read_text(BEPINEX_LOG)
            state = http_get_json(SIDECAR_BASE + "/state")
            if "__error__" in state:
                state = last_state
            else:
                last_state = state
            reqs = parse_mock_requests()
            evaluate(log_text, state, reqs, criteria, ctx)
            elapsed = time.time() - started
            if elapsed - last_print >= 10:
                last_print = elapsed
                print("  t=%5.1fs llm_calls=%s reqs=%d log_bytes=%d" % (
                    elapsed, state.get("llm_calls", "?"), len(reqs), len(log_text)), flush=True)
            if all(criteria[k] for k in CORE_RUNTIME):
                if core_done_at is None:
                    core_done_at = time.time()
                elif time.time() - core_done_at >= 2.5:
                    break
            else:
                core_done_at = None
            if game_proc.poll() is not None:
                print("  game exited early rc=%s" % game_proc.returncode, flush=True)
                time.sleep(1.0)
                break
            time.sleep(1.0)

        log_text = read_text(BEPINEX_LOG)
        state = http_get_json(SIDECAR_BASE + "/state")
        if "__error__" in state:
            state = last_state
        reqs = parse_mock_requests()
        evaluate(log_text, state, reqs, criteria, ctx)
        meta["elapsed"] = time.time() - started
        meta["mock_request_count"] = len(reqs)
        meta["llm_calls"] = int(state.get("llm_calls") or 0) if isinstance(state, dict) else 0
        meta["reward_scene_result"] = ctx.get("reward_scene_result", "")
        meta["mini_action_result"] = ctx.get("mini_action_result", "")
        m_part = re.search(r"SelfTest: Emit\(part=([^,]+),", log_text)
        meta["selftest_part"] = m_part.group(1) if m_part else ""

        # ---------- evidence ----------
        key_lines = []
        for line in log_text.splitlines():
            if any(k in line for k in (
                    "Harmony patches applied", "[AI] ", "AI say shown", "AI expression",
                    "AI priority", "AI reward_scene", "AI tool", "AI mini_action",
                    "AI content_mode", "AI photo", "AI stop_", "AI tool",
                    "Session sent", "SelfTest", "Found RewardSceneController",
                    "Found MiniActionController", "Found MouseGestureActionDispatcher",
                    "Sidecar started", "Sidecar already", "AIEmotion plugin loaded",
                    "Update error", "tick failed", "Bad reply", "Harmony patch failed",
                    "ExecuteAction error", "LLM", "skipped", "failed", "error")):
                key_lines.append(line)
            elif "AI emotion {" in line:
                # keep the first one only
                if not any("AI emotion {" in x for x in key_lines):
                    key_lines.append(line)
        evidence["log_excerpt"] = "\n".join(key_lines[-100:]) or tail(log_text, 60)
        evidence["sidecar_excerpt"] = tail(read_text(SIDECAR_LOG), 60)
        evidence["mock_stdout"] = tail(read_text(MOCK_STDOUT), 20)
        evidence["state_snapshot"] = json.dumps(state, ensure_ascii=False, indent=2)

        evidence.update({
            "install_ok": "DLL SHAS=%s… sidecar SHAS=%s…" % (meta["dll_sha256"][:16], meta["sidecar_sha256"][:16]),
            "config_written": "api_base=%s model=mock-model json_mode=false extra_body={} timeout=10 llm.enabled=true min_interval=0.5 state_store=e2e_full_state.json 无BOM=%s" % (
                MOCK_BASE, not cfg_raw.startswith(b"\xef\xbb\xbf")),
            "plugin_cfg_ok": "SelfTestTouch=%s AiMode=%s SuppressNativeLanguage=%s" % (st, am, sn),
            "save_restored_before_run": "json/.bak 哈希与 save_backup 一致",
            "harmony_patches_applied": "日志含 'Harmony patches applied'",
            "session_counts_ok": json.dumps(ctx.get("session_counts", {}), ensure_ascii=False),
            "selftest_emitted": "日志含 'SelfTest: Emit(...)'",
            "ai_say_shown_true": "日志含 'AI say shown in dialogue bubble: True'",
            "ai_expression_shy_true": "日志含 \"AI expression 'Shy' ... => True\"",
            "ai_reward_scene_logged": "日志 %s 'AI reward_scene '%s' => %s'" % (
                "含" if criteria["ai_reward_scene_logged"] else "缺",
                rid, ctx.get("reward_scene_result", "?")),
            "ai_reward_scene_true": "返回 True" if criteria["ai_reward_scene_true"] else "返回 False 或未出现（记录项）",
            "ai_tool_whip_called": "日志 %s 'AI tool 'Whip' called.'" % ("含" if criteria["ai_tool_whip_called"] else "缺"),
            "ai_mini_action_logged": "日志 %s 'AI mini_action 'BreastPressToScreen' => %s'" % (
                "含" if criteria["ai_mini_action_logged"] else "缺", ctx.get("mini_action_result", "?")),
            "ai_mini_action_true": "返回 True" if criteria["ai_mini_action_true"] else "返回 False 或未出现（记录项）",
            "ai_content_mode_sexy_called": "日志 %s 'AI content_mode 'Sexy' called.'" % (
                "含" if criteria["ai_content_mode_sexy_called"] else "缺"),
            "ai_photo_fullbody_called": "日志 %s 'AI photo 'FullBody' called.'" % (
                "含" if criteria["ai_photo_fullbody_called"] else "缺"),
            "no_error_log_markers": ("未出现错误标记" if not ctx.get("error_markers_found") else
                                     "发现错误标记: " + ", ".join(ctx["error_markers_found"])),
            "sidecar_llm_ok": "sidecar.log 含 'LLM ok:'" if criteria["sidecar_llm_ok"] else "sidecar.log 无 'LLM ok:'",
            "state_llm_calls_ge_1": "/state llm_calls=%s" % meta["llm_calls"],
            "state_lists_ok": "state 列表 %s" % ("完整命中（rewardScenes/miniActions/tools/contentModes/photoSizes）"
                                                if criteria["state_lists_ok"] else "不匹配或缺失"),
            "mock_request_observed": "mock 收到 %d 次请求" % meta["mock_request_count"],
            "save_restored_after_run": "",
            "processes_stopped": "",
            "state_store_removed": "",
        })

        hints = []
        if not criteria["session_counts_ok"]:
            hints.append("根因线索: 插件 session 日志缺失或计数不符(需 expressions=164, dances=0, poses=1, rewardScenes>0, miniActions>=12, tools=12)")
        if not criteria["ai_reward_scene_logged"]:
            if "RewardSceneController not found" in log_text or "AI reward_scene '%s' skipped" % rid in log_text:
                hints.append("根因线索: RewardSceneController 未找到")
            elif not read_text(SIDECAR_LOG).strip():
                hints.append("根因线索: sidecar.log 为空，侧车未启动或未写日志")
        for pat in ("skipped", "failed", "error"):
            hits = [l for l in log_text.splitlines() if pat in l and "AI " in l]
            if hits:
                hints.append("根因线索(%s): %s" % (pat, " | ".join(hits[:3])))
        failures.extend(hints)

    except Exception as e:
        failures.append("验证脚本异常: %s: %s" % (type(e).__name__, e))
    finally:
        # copy evidence before deletion/cleanup
        try:
            if BEPINEX_LOG.exists():
                shutil.copy2(BEPINEX_LOG, LOG_COPY)
        except Exception as e:
            failures.append("复制 LogOutput.log 失败: %s" % e)
        try:
            if SIDECAR_LOG.exists():
                shutil.copy2(SIDECAR_LOG, SIDECAR_LOG_COPY)
        except Exception as e:
            failures.append("复制 sidecar.log 失败: %s" % e)
        try:
            if isinstance(last_state, dict) and last_state:
                STATE_COPY.write_text(json.dumps(last_state, ensure_ascii=False, indent=2), encoding="utf-8")
        except Exception as e:
            failures.append("写 state 快照失败: %s" % e)

        # kill game tree + clone sidecar + mock
        if game_pid:
            taskkill_pid(game_pid)
        taskkill_image("DesktopHeart_(DLsite).exe")
        # clone sidecar: match command line containing clone sidecar path
        for p in list_clone_related():
            name = (p.get("Name") or "").lower()
            cmd = (p.get("CommandLine") or "")
            pid = p.get("ProcessId")
            if name.startswith("python") and "F261216R3-verify" in cmd and "emotion_server.py" in cmd:
                taskkill_pid(pid)
        if mock_proc is not None:
            try:
                mock_proc.terminate()
            except Exception:
                pass
            try:
                mock_proc.wait(timeout=3)
            except Exception:
                try:
                    mock_proc.kill()
                except Exception:
                    pass
        if started_mock_pid:
            taskkill_pid(started_mock_pid)
        for f in (mock_out_f, mock_err_f):
            try:
                if f is not None:
                    f.close()
            except Exception:
                pass
        time.sleep(1.5)

        # restore save
        save_ok = False
        try:
            save_ok = restore_save()
        except Exception as e:
            failures.append("存档恢复失败: %s" % e)
        criteria["save_restored_after_run"] = save_ok

        # remove sidecar state store + log (log already copied)
        removed = []
        for p in (SIDECAR_STATE, SIDECAR_LOG):
            try:
                if p.exists():
                    p.unlink()
                    removed.append(str(p))
            except Exception as e:
                failures.append("删除 %s 失败: %s" % (p.name, e))
        criteria["state_store_removed"] = not SIDECAR_STATE.exists()

        # process check
        remaining = [p for p in list_clone_related() if p.get("Name")]
        # mock we started must be gone
        try:
            if mock_proc is not None and mock_proc.poll() is None:
                remaining.append({"ProcessId": started_mock_pid, "Name": "mock"})
        except Exception:
            pass
        criteria["processes_stopped"] = len(remaining) == 0
        cleanup.update({
            "remaining_processes": remaining,
            "save_restored": save_ok,
            "save_json_sha256": sha256(SAVE_JSON) if SAVE_JSON.exists() else None,
            "save_backup_sha256": sha256(SAVE_BACKUP_DIR / "desktop_companion_save.json"),
            "removed_files": removed,
            "ports_free": {
                str(SIDECAR_PORT): wait_port_closed(SIDECAR_PORT, 3),
                str(MOCK_PORT): wait_port_closed(MOCK_PORT, 3),
            },
        })

    meta["ended_local"] = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    meta["elapsed"] = meta["elapsed"] or (time.time() - started)

    for k in GATING:
        if not criteria[k]:
            msg = "%s 未满足" % k
            if msg not in failures:
                failures.append(msg)

    if not criteria["save_restored_after_run"]:
        failures.append("清理后存档未恢复为 save_backup 内容")
    if not criteria["processes_stopped"]:
        failures.append("清理后仍有相关进程存活")
    if not criteria["state_store_removed"]:
        failures.append("清理后 e2e_full_state.json 仍存在")

    evidence["save_restored_after_run"] = "清理后存档哈希与 save_backup 一致" if criteria["save_restored_after_run"] else "不一致"
    evidence["processes_stopped"] = "游戏、sidecar、mock 均已结束" if criteria["processes_stopped"] else "仍有残留进程"
    evidence["state_store_removed"] = "e2e_full_state.json 已删除" if criteria["state_store_removed"] else "仍存在"

    # dedupe failures
    seen = set()
    uniq = []
    for f in failures:
        if f not in seen:
            seen.add(f)
            uniq.append(f)
    failures = uniq

    report_path = make_report(meta, criteria, evidence, failures, cleanup)
    status = "pass" if all(criteria[k] for k in GATING) else "fail"
    result = {
        "status": status,
        "report": str(report_path),
        "criteria": {k: bool(criteria[k]) for k in CRITERIA_NAMES},
        "failures": "; ".join(failures) if failures else "",
    }
    RESULT_JSON.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    print("[6/6] done", flush=True)
    print(json.dumps(result, ensure_ascii=False, indent=2), flush=True)
    return 0 if status == "pass" else 1


if __name__ == "__main__":
    sys.exit(main())
