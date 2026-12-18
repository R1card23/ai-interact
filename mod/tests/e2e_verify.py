#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""End-to-end validator for DesktopHeart AI Emotion.

Installs the compiled plugin + sidecar into the verify clone, points the
sidecar at the local mock OpenAI server, restores the save backup, launches
the game with SelfTestTouch enabled, and verifies the complete
touch -> sidecar -> mock LLM -> plugin action chain.

Writes only under tests/e2e_* plus the explicitly allowed verify-clone
installation/config/save locations. Always restores the save and kills the
processes it launched.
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
import urllib.error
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
SIDECAR_STATE = SIDECAR_DIR / "state_store.json"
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
REPORT = TESTS / "e2e_report.md"
MOCK_STDOUT = TESTS / "e2e_mock_stdout.log"
MOCK_REQUESTS = TESTS / "e2e_mock_requests.jsonl"
MOCK_STDERR = TESTS / "e2e_mock_stderr.log"
LOG_COPY = TESTS / "e2e_logoutput.log"
SIDECAR_LOG_COPY = TESTS / "e2e_sidecar.log"
RESULT_JSON = TESTS / "e2e_result.json"

MOCK_PORT = 18999
SIDECAR_PORT = 8765
MOCK_BASE = f"http://127.0.0.1:{MOCK_PORT}/v1"
SIDECAR_BASE = f"http://127.0.0.1:{SIDECAR_PORT}"
TIMEOUT_SECONDS = 170

ERROR_PATTERNS = [
    "Update error",
    "Harmony patch failed",
    "tick failed",
    "Bad reply",
]

# Criteria names are part of the JSON contract returned to the lead.
CRITERIA_NAMES = [
    "plugin_installed",
    "sidecar_installed",
    "config_written",
    "plugin_config_selftest",
    "save_restored_before_run",
    "harmony_patches_applied",
    "selftest_emitted",
    "ai_dialogue_logged",
    "ai_say_shown_true",
    "ai_expression_shy_true",
    "ai_emotion_updated",
    "sidecar_llm_calls_ge_1",
    "mock_request_observed",
    "mock_request_auth_model_ok",
    "sidecar_llm_ok",
    "no_error_log_markers",
    "session_expressions_164",
    "ai_said_log_written",
    "save_restored_after_run",
    "processes_stopped",
]

# Runtime criteria that end the polling loop once satisfied. The two save /
# process criteria are filled during cleanup; session count and ai_said.log
# are auxiliary observations.
CORE_RUNTIME_CRITERIA = [
    "harmony_patches_applied",
    "selftest_emitted",
    "ai_dialogue_logged",
    "ai_say_shown_true",
    "ai_expression_shy_true",
    "ai_emotion_updated",
    "sidecar_llm_calls_ge_1",
    "mock_request_observed",
    "mock_request_auth_model_ok",
    "sidecar_llm_ok",
    "no_error_log_markers",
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
    ps = "powershell.exe"
    rc, out, err = run([ps, "-NoProfile", "-Command", script], timeout=30)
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


def list_target_processes():
    script = (
        "$p = Get-CimInstance Win32_Process | Where-Object { "
        "$_.Name -eq 'DesktopHeart_(DLsite).exe' -or "
        "($_.Name -eq 'python.exe' -and ($_.CommandLine -like '*emotion_server.py*' -or $_.CommandLine -like '*mock_openai.py*')) "
        "}; @($p | Select-Object ProcessId,Name,CommandLine) | ConvertTo-Json -Compress"
    )
    return ps_json(script)


def taskkill_pid(pid):
    if not pid:
        return
    run(["taskkill", "/F", "/T", "/PID", str(pid)], timeout=20)


def taskkill_image(image):
    run(["taskkill", "/F", "/T", "/IM", image], timeout=20)


def kill_stale_processes():
    """Kill leftovers from earlier e2e attempts that would hold the ports/save."""
    killed = []
    for p in list_target_processes():
        pid = p.get("ProcessId")
        name = (p.get("Name") or "")
        cmd = (p.get("CommandLine") or "")
        if name.lower() == "desktopheart_(dlsite).exe":
            taskkill_pid(pid)
            killed.append((pid, name))
        elif name.lower() == "python.exe" and (
            "emotion_server.py" in cmd or "mock_openai.py" in cmd
        ):
            taskkill_pid(pid)
            killed.append((pid, name))
    if killed:
        time.sleep(1.5)
    return killed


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


def wait_port_open(port, timeout=5.0):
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
        lines.append(f"[{section}]")
        lines.append(f"{key} = {value}")
        return "\n".join(lines) + "\n"
    key_re = re.compile(r"^\s*" + re.escape(key) + r"\s*=")
    for i in range(sec_start + 1, sec_end):
        if key_re.match(lines[i]):
            lines[i] = f"{key} = {value}"
            return "\n".join(lines) + "\n"
    lines.insert(sec_end, f"{key} = {value}")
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
    cfg["openai"]["api_base"] = MOCK_BASE
    cfg["openai"]["api_key"] = "test-key"
    cfg["openai"]["model"] = "mock-model"
    cfg["llm"]["enabled"] = True
    cfg["llm"]["min_interval_seconds"] = 0.5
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


def evaluate(log_text, state, reqs, criteria):
    criteria["harmony_patches_applied"] = "Harmony patches applied" in log_text
    criteria["selftest_emitted"] = "SelfTest: Emit(part=" in log_text
    criteria["ai_dialogue_logged"] = bool(
        re.search(r"DesktopHeart AI Emotion\] \[AI\] \S", log_text)
    )
    criteria["ai_say_shown_true"] = bool(
        re.search(r"AI say shown in dialogue bubble: True", log_text)
    )
    criteria["ai_expression_shy_true"] = bool(
        re.search(r"AI expression 'Shy'.*=> True", log_text)
    )
    criteria["ai_emotion_updated"] = bool(re.search(r"AI emotion \{", log_text))
    criteria["no_error_log_markers"] = not any(p in log_text for p in ERROR_PATTERNS)
    criteria["session_expressions_164"] = bool(
        re.search(r"Session sent, available expressions: 164\b", log_text)
    )
    criteria["sidecar_llm_calls_ge_1"] = bool(
        isinstance(state, dict) and int(state.get("llm_calls") or 0) >= 1
    )
    criteria["mock_request_observed"] = len(reqs) >= 1
    criteria["mock_request_auth_model_ok"] = any(
        str(r.get("path", "")).endswith("/chat/completions")
        and r.get("auth") == "Bearer test-key"
        and r.get("model") == "mock-model"
        for r in reqs
    )
    criteria["sidecar_llm_ok"] = "LLM ok:" in read_text(SIDECAR_LOG)
    criteria["ai_said_log_written"] = bool(read_text(AI_SAID_LOG).strip())
    return criteria


def make_report(meta, criteria, evidence, failures, cleanup):
    lines = []
    lines.append("# DesktopHeart AI Emotion 端到端验证报告")
    lines.append("")
    lines.append(f"- 时间: {meta['started_local']} ~ {meta['ended_local']}")
    lines.append(f"- 结果: **{'PASS' if not failures else 'FAIL'}**")
    lines.append(f"- 游戏: `{GAME_EXE}`")
    lines.append(f"- 轮询时长: {meta['elapsed']:.1f}s / 上限 {TIMEOUT_SECONDS}s")
    lines.append(f"- 插件 DLL SHA256: `{meta['dll_sha256']}`")
    lines.append(f"- 侧车脚本 SHA256: `{meta['sidecar_sha256']}`")
    lines.append(f"- Mock 请求数: {meta['mock_request_count']}")
    lines.append(f"- 最终 /state llm_calls: {meta['llm_calls']}")
    lines.append("")
    lines.append("## 判定项")
    lines.append("")
    lines.append("| 判定项 | 结果 | 证据 |")
    lines.append("|---|---|---|")
    for name in CRITERIA_NAMES:
        ok = bool(criteria.get(name))
        lines.append(f"| {name} | {'PASS' if ok else 'FAIL'} | {evidence.get(name, '')} |")
    lines.append("")
    selftest_part = meta.get("selftest_part")
    if selftest_part and selftest_part != "Head":
        lines.append(
            f"> 观察: SelfTestTouch 实际触发部件为 `{selftest_part}`。"
            "插件优先查找 `Head`，当前活动场景未枚举到 Head 的 CharacterBodyPart，"
            "回退到首个部件；合成的 Emit 链路本身已完整验证。"
        )
        lines.append("")
    if failures:
        lines.append("## 失败根因")
        lines.append("")
        for f in failures:
            lines.append(f"- {f}")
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
    lines.append("## mock 请求摘要")
    lines.append("")
    lines.append("```json")
    lines.append(evidence.get("mock_summary", ""))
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
    lines.append("python H:\\F261216R3-rework\\ai_emotion\\tests\\e2e_verify.py")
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
        "started_local": started_local,
        "ended_local": "",
        "elapsed": 0.0,
        "dll_sha256": "",
        "sidecar_sha256": "",
        "mock_request_count": 0,
        "llm_calls": 0,
    }
    evidence = {}
    cleanup = {}
    mock_proc = None
    mock_out_f = None
    mock_err_f = None
    game_proc = None
    game_pid = None
    started_mock_pid = None

    try:
        print("[1/5] install + restore", flush=True)
        kill_stale_processes()
        wait_port_closed(SIDECAR_PORT, 5)
        wait_port_closed(MOCK_PORT, 5)

        # --- install plugin DLL ---
        PLUGINS.mkdir(parents=True, exist_ok=True)
        shutil.copy2(SRC_DLL, PLUGIN_DLL)
        criteria["plugin_installed"] = (
            PLUGIN_DLL.exists() and sha256(PLUGIN_DLL) == sha256(SRC_DLL)
        )
        meta["dll_sha256"] = sha256(PLUGIN_DLL)

        # --- install sidecar + config ---
        SIDECAR_DIR.mkdir(parents=True, exist_ok=True)
        shutil.copy2(SRC_SIDECAR, SIDECAR_SCRIPT)
        criteria["sidecar_installed"] = (
            SIDECAR_SCRIPT.exists() and sha256(SIDECAR_SCRIPT) == sha256(SRC_SIDECAR)
        )
        meta["sidecar_sha256"] = sha256(SIDECAR_SCRIPT)
        cfg = write_sidecar_config()
        cfg_raw = SIDECAR_CONFIG.read_bytes()
        cfg_ok = (
            not cfg_raw.startswith(b"\xef\xbb\xbf")
            and cfg["openai"]["api_base"] == MOCK_BASE
            and cfg["openai"]["api_key"] == "test-key"
            and cfg["openai"]["model"] == "mock-model"
            and cfg["llm"]["enabled"] is True
            and float(cfg["llm"]["min_interval_seconds"]) == 0.5
        )
        criteria["config_written"] = cfg_ok
        for p in (SIDECAR_STATE, SIDECAR_LOG):
            try:
                p.unlink()
            except FileNotFoundError:
                pass
        try:
            AI_SAID_LOG.unlink()
        except FileNotFoundError:
            pass

        # --- plugin config ---
        cfg_text = ensure_plugin_config()
        criteria["plugin_config_selftest"] = bool(
            re.search(r"^\s*SelfTestTouch\s*=\s*true\s*$", cfg_text, re.M)
        )

        # --- restore save before launch ---
        criteria["save_restored_before_run"] = restore_save()

        # --- clear BepInEx log ---
        BEPINEX_LOG.parent.mkdir(parents=True, exist_ok=True)
        BEPINEX_LOG.write_text("", encoding="utf-8")

        print("[2/5] start mock OpenAI", flush=True)
        mock_out_f = open(MOCK_STDOUT, "w", encoding="utf-8")
        mock_err_f = open(MOCK_STDERR, "w", encoding="utf-8")
        env = os.environ.copy()
        env["MOCK_OPENAI_EXPRESSION"] = "Shy"
        env["MOCK_OPENAI_LOG"] = str(MOCK_REQUESTS)
        env["PYTHONIOENCODING"] = "utf-8"
        mock_proc = subprocess.Popen(
            [sys.executable, str(MOCK_SCRIPT), str(MOCK_PORT), str(MOCK_REQUESTS)],
            cwd=str(TESTS), env=env, stdout=mock_out_f, stderr=mock_err_f,
            creationflags=getattr(subprocess, "CREATE_NEW_PROCESS_GROUP", 0),
        )
        started_mock_pid = mock_proc.pid
        if not wait_port_open(MOCK_PORT, 8):
            raise RuntimeError("mock OpenAI did not listen on port %d" % MOCK_PORT)
        print("mock pid=%s" % mock_proc.pid, flush=True)

        print("[3/5] launch game", flush=True)
        game_proc = subprocess.Popen(
            [str(GAME_EXE)], cwd=str(GAME_DIR),
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
            creationflags=getattr(subprocess, "CREATE_NEW_PROCESS_GROUP", 0),
        )
        game_pid = game_proc.pid
        print("game pid=%s" % game_pid, flush=True)

        print("[4/5] poll log/state up to %ds" % TIMEOUT_SECONDS, flush=True)
        deadline = started + TIMEOUT_SECONDS
        last_state = {}
        last_print = 0.0
        core_done_at = None
        while time.time() < deadline:
            log_text = read_text(BEPINEX_LOG)
            state = http_get_json(SIDECAR_BASE + "/state")
            if "__error__" in state:
                state = last_state if last_state else {}
            else:
                last_state = state
            reqs = parse_mock_requests()
            evaluate(log_text, state, reqs, criteria)
            elapsed = time.time() - started
            if elapsed - last_print >= 10:
                last_print = elapsed
                print("  t=%5.1fs llm_calls=%s reqs=%d log_bytes=%d" % (
                    elapsed, state.get("llm_calls", "?"), len(reqs), len(log_text)
                ), flush=True)
            if all(criteria[k] for k in CORE_RUNTIME_CRITERIA):
                # Keep polling briefly so auxiliary evidence (session count,
                # ai_said.log) lands before the run is torn down.
                if core_done_at is None:
                    core_done_at = time.time()
                elif time.time() - core_done_at >= 2.5:
                    break
            else:
                core_done_at = None
            if game_proc.poll() is not None:
                print("game exited early rc=%s" % game_proc.returncode, flush=True)
                break
            time.sleep(1.0)

        log_text = read_text(BEPINEX_LOG)
        state = http_get_json(SIDECAR_BASE + "/state")
        if "__error__" in state:
            state = last_state if last_state else {}
        reqs = parse_mock_requests()
        evaluate(log_text, state, reqs, criteria)
        meta["elapsed"] = time.time() - started
        meta["mock_request_count"] = len(reqs)
        meta["llm_calls"] = int(state.get("llm_calls") or 0) if isinstance(state, dict) else 0

        # Evidence excerpts
        key_lines = []
        emotion_lines = []
        for line in log_text.splitlines():
            if "AI emotion" in line:
                emotion_lines.append(line)
                continue
            if any(k in line for k in (
                "Harmony patches applied", "SelfTest", "Session sent", "[AI] ",
                "AI say shown", "AI expression", "AI priority",
                "LLM", "Update error", "tick failed", "Bad reply",
                "Harmony patch failed", "Sidecar started", "Sidecar already",
                "AIEmotion plugin loaded", "Found Character",
            )):
                key_lines.append(line)
        if emotion_lines:
            key_lines.append(emotion_lines[0])
            if len(emotion_lines) > 2:
                key_lines.append("... (%d 行 AI emotion 衰减更新省略) ..." % (len(emotion_lines) - 2))
            if len(emotion_lines) > 1:
                key_lines.append(emotion_lines[-1])
        evidence["log_excerpt"] = "\n".join(key_lines[-80:]) or tail(log_text, 40)
        evidence["sidecar_excerpt"] = tail(read_text(SIDECAR_LOG), 80)
        evidence["mock_stdout"] = tail(read_text(MOCK_STDOUT), 20)
        m = re.search(r"SelfTest: Emit\(part=([^,]+),", log_text)
        meta["selftest_part"] = m.group(1) if m else ""
        summary = []
        for r in reqs[-5:]:
            msgs = r.get("messages") or []
            summary.append({
                "path": r.get("path"),
                "auth": r.get("auth"),
                "model": r.get("model"),
                "message_count": len(msgs),
                "has_system_prompt": bool(msgs and msgs[0].get("role") == "system"),
                "last_user_has_touch_events": bool(
                    msgs and "touch_events" in str(msgs[-1].get("content", ""))
                ),
            })
        evidence["mock_summary"] = json.dumps(summary, ensure_ascii=False, indent=2)
        evidence["state_snapshot"] = json.dumps(state, ensure_ascii=False, indent=2)

        # Evidence cells
        evidence.update({
            "plugin_installed": f"DLL 已复制，SHA256={meta['dll_sha256'][:16]}…",
            "sidecar_installed": f"emotion_server.py 已复制，SHA256={meta['sidecar_sha256'][:16]}…",
            "config_written": f"api_base={MOCK_BASE}, model=mock-model, llm.min_interval_seconds=0.5, 无 BOM",
            "plugin_config_selftest": "SelfTestTouch=true（同时 AiMode=true, SuppressNativeLanguage=true）",
            "save_restored_before_run": "desktop_companion_save.json 与 .bak 哈希与 save_backup 一致",
            "harmony_patches_applied": "日志含 'Harmony patches applied'",
            "selftest_emitted": f"日志含 'SelfTest: Emit(part={meta.get('selftest_part') or '...'}, gesture=Click) called.'",
            "ai_dialogue_logged": "日志含 'DesktopHeart AI Emotion] [AI] ...'",
            "ai_say_shown_true": "日志含 'AI say shown in dialogue bubble: True'",
            "ai_expression_shy_true": "日志含 \"AI expression 'Shy' ... => True\"",
            "ai_emotion_updated": "日志含 'AI emotion {...}'",
            "sidecar_llm_calls_ge_1": f"/state llm_calls={meta['llm_calls']}",
            "mock_request_observed": f"mock 收到 {meta['mock_request_count']} 次请求",
            "mock_request_auth_model_ok": "Authorization=Bearer test-key, model=mock-model, /v1/chat/completions",
            "sidecar_llm_ok": "sidecar.log 含 'LLM ok:'",
            "no_error_log_markers": "日志未出现 " + " / ".join(ERROR_PATTERNS),
            "session_expressions_164": "日志含 'Session sent, available expressions: 164'",
            "ai_said_log_written": "ai_said.log: " + (tail(read_text(AI_SAID_LOG), 1) or "<空>"),
            "save_restored_after_run": "清理后存档哈希与 save_backup 一致",
            "processes_stopped": "游戏、sidecar、mock 进程均已结束",
        })

        # Failures with root-cause hints
        for k in CRITERIA_NAMES:
            if k in ("save_restored_after_run", "processes_stopped"):
                continue
            if not criteria[k]:
                failures.append(f"{k} 未满足")
        if failures:
            if not criteria["sidecar_llm_calls_ge_1"] or not criteria["mock_request_observed"]:
                if "session send failed" in log_text or "tick failed" in log_text:
                    failures.append("根因线索: 插件到 sidecar 的 HTTP 调用失败（见日志中的 session/tick 错误）")
                if "Update error" in log_text:
                    failures.append("根因线索: 插件 Update 抛异常（见日志 'Update error'）")
                if "Harmony patch failed" in log_text:
                    failures.append("根因线索: Harmony patch 失败")
                if not read_text(SIDECAR_LOG).strip():
                    failures.append("根因线索: sidecar.log 为空，侧车未启动或未写日志")
            if not criteria["ai_expression_shy_true"] and criteria["mock_request_observed"]:
                failures.append("根因线索: mock 已返回 Shy，但插件未记录成功应用（可能不在 availableExpressions 或 ApplyTemporaryExpressionById 返回 false）")
            if not criteria["ai_say_shown_true"] and criteria["ai_dialogue_logged"]:
                failures.append("根因线索: 已执行 say 动作，但 ShowDialogue 抛异常或 presentation 未解析")

    except Exception as e:
        failures.append(f"验证脚本异常: {type(e).__name__}: {e}")
    finally:
        # --- copy evidence before deleting ---
        try:
            if BEPINEX_LOG.exists():
                shutil.copy2(BEPINEX_LOG, LOG_COPY)
        except Exception:
            pass
        try:
            if SIDECAR_LOG.exists():
                shutil.copy2(SIDECAR_LOG, SIDECAR_LOG_COPY)
        except Exception:
            pass

        # --- kill game tree ---
        if game_pid:
            taskkill_pid(game_pid)
        # kill any remaining game processes by image name (test clone only)
        taskkill_image("DesktopHeart_(DLsite).exe")
        # --- kill sidecar started by the plugin ---
        for p in list_target_processes():
            name = (p.get("Name") or "").lower()
            cmd = (p.get("CommandLine") or "")
            pid = p.get("ProcessId")
            if name == "python.exe" and "emotion_server.py" in cmd:
                taskkill_pid(pid)
        # --- kill mock we started ---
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

        # --- restore save ---
        save_ok = False
        try:
            save_ok = restore_save()
        except Exception as e:
            failures.append(f"存档恢复失败: {e}")
        criteria["save_restored_after_run"] = save_ok

        # --- verify processes stopped ---
        remaining = list_target_processes()
        remaining = [p for p in remaining if p.get("Name")]
        criteria["processes_stopped"] = len(remaining) == 0
        cleanup = {
            "game_pid": game_pid,
            "mock_pid": started_mock_pid,
            "remaining_processes": remaining,
            "save_restored": save_ok,
            "save_json_sha256": sha256(SAVE_JSON) if SAVE_JSON.exists() else None,
            "save_backup_sha256": sha256(SAVE_BACKUP_DIR / "desktop_companion_save.json"),
            "sidecar_log_copied": SIDECAR_LOG_COPY.exists(),
            "bepinex_log_copied": LOG_COPY.exists(),
        }

        # --- remove sidecar state_store.json (and sidecar.log after copy) ---
        removed = []
        for p in (SIDECAR_STATE, SIDECAR_LOG):
            try:
                if p.exists():
                    p.unlink()
                    removed.append(str(p))
            except Exception as e:
                failures.append(f"删除 {p.name} 失败: {e}")
        cleanup["removed_files"] = removed
        cleanup["ports_free"] = {
            "8765": wait_port_closed(SIDECAR_PORT, 3),
            "18999": wait_port_closed(MOCK_PORT, 3),
        }

    meta["ended_local"] = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    meta["elapsed"] = meta["elapsed"] or (time.time() - started)

    # Failures from cleanup criteria
    if not criteria["save_restored_after_run"]:
        failures.append("清理后存档未恢复为 save_backup 内容")
    if not criteria["processes_stopped"]:
        failures.append("清理后仍有相关进程存活")

    # Recompute final status
    if not all(criteria.values()):
        # ensure failures list covers every false criterion
        for k in CRITERIA_NAMES:
            if not criteria[k]:
                msg = f"{k} 未满足"
                if msg not in failures and not any(f.startswith(k) for f in failures):
                    failures.append(msg)

    report_path = make_report(meta, criteria, evidence, failures, cleanup)
    result = {
        "status": "pass" if all(criteria.values()) else "fail",
        "criteria": {k: bool(criteria[k]) for k in CRITERIA_NAMES},
        "report": str(report_path),
        "failures": "; ".join(failures) if failures else "",
    }
    RESULT_JSON.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    print("[5/5] done", flush=True)
    print(json.dumps(result, ensure_ascii=False, indent=2), flush=True)
    return 0 if result["status"] == "pass" else 1


if __name__ == "__main__":
    sys.exit(main())
