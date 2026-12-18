#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""End-to-end test: mock OpenAI server -> sidecar -> HTTP responses.

Covers:
  - /session with availableExpressions / availableDances / availablePoses and the
    extended allow-lists (availableRewardScenes / availableMiniActions /
    availableTools / availableContentModes / availablePhotoSizes) + /state echo
  - LLM dance/pose fields accepted and turned into dance/pose actions
  - LLM extended fields (reward_scene / tool / mini_action / content_mode / photo)
    accepted only when they hit the corresponding available* list
  - reverse validation: values outside a non-empty list and values returned while
    the lists are empty are both ignored
  - stop_reward / stop_all flags from the LLM become stop actions
  - outgoing Chat Completions request (model, messages, Authorization: Bearer)
  - state.aiMode=false suppresses all actions (rules + LLM) while emotion still updates
  - state.aiMode=true resumes normal rule/LLM behavior
"""
import json
import os
import socket
import subprocess
import sys
import time
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
SIDECAR_DIR = os.path.normpath(os.path.join(HERE, "..", "sidecar"))
MOCK_PORT = 18999
SIDE_PORT = 18765
MOCK_LOG = os.path.join(HERE, "mock_requests.jsonl")
STATE_FILE = os.path.join(HERE, "test_state.json")

test_cfg = {
    "server": {"host": "127.0.0.1", "port": SIDE_PORT},
    "openai": {"api_base": "http://127.0.0.1:%d/v1" % MOCK_PORT, "api_key": "test-key",
               "model": "mock-model", "timeout_seconds": 10, "max_tokens": 100},
    "llm": {"enabled": True, "min_interval_seconds": 0.3, "history_size": 6, "max_events_per_call": 12},
    "state_store": "test_state.json",
}
cfg_path = os.path.join(HERE, "test_config.json")
with open(cfg_path, "w", encoding="utf-8") as f:
    json.dump(test_cfg, f, ensure_ascii=False, indent=2)


def post(url, obj):
    data = json.dumps(obj).encode("utf-8")
    req = urllib.request.Request(url, data=data, headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=10) as r:
        return json.loads(r.read().decode("utf-8"))


def get(url):
    with urllib.request.urlopen(url, timeout=10) as r:
        return json.loads(r.read().decode("utf-8"))


def read_mock_log():
    if not os.path.exists(MOCK_LOG):
        return []
    out = []
    with open(MOCK_LOG, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if line:
                try:
                    out.append(json.loads(line))
                except Exception:
                    pass
    return out


def kinds_of(actions):
    return [a.get("kind") for a in actions]


env = dict(os.environ)
env.setdefault("PYTHONIOENCODING", "utf-8")
# Extended fields returned by the mock (all valid for the phase-1 allow-lists).
env["MOCK_REWARD_SCENE"] = "r1"
env["MOCK_TOOL"] = "Whip"
env["MOCK_MINI_ACTION"] = "BreastPressToScreen"
env["MOCK_CONTENT_MODE"] = "Sexy"
env["MOCK_PHOTO"] = "FullBody"
env["MOCK_STOP_REWARD"] = ""
env["MOCK_STOP_ALL"] = ""
mock = subprocess.Popen([sys.executable, os.path.join(HERE, "mock_openai.py"), str(MOCK_PORT), MOCK_LOG],
                        stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8",
                        errors="replace", env=env)
side = subprocess.Popen([sys.executable, os.path.join(SIDECAR_DIR, "emotion_server.py"),
                         "--config", cfg_path],
                        stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8",
                        errors="replace", env=env)
try:
    base = "http://127.0.0.1:%d" % SIDE_PORT
    ok = False
    for _ in range(50):
        try:
            h = get(base + "/health")
            ok = h.get("ok")
            break
        except Exception:
            time.sleep(0.2)
    assert ok, "sidecar did not start"
    print("health:", h)

    # ---------- phase 1: aiMode absent (default on), full action set ----------
    session = post(base + "/session", {
        "availableExpressions": ["expr_normal", "expr_shy", "expr_happy", "expr_aroused"],
        "availableDances": ["d1", "d2"],
        "availablePoses": ["p1", "p2"],
        "availableRewardScenes": ["r1", "r2"],
        "availableMiniActions": ["BreastPressToScreen"],
        "availableTools": ["Whip"],
        "availableContentModes": ["Safe", "Sexy", "Adult"],
        "availablePhotoSizes": ["FullBody"],
        "currentExpression": "expr_normal",
    })
    print("session:", session)
    assert session.get("ok") is True
    assert session.get("rewardScenes") == 2 and session.get("miniActions") == 1, session
    assert session.get("tools") == 1 and session.get("contentModes") == 3, session
    assert session.get("photoSizes") == 1, session
    st = get(base + "/state")
    assert st.get("availableExpressions")[:4] == ["expr_normal", "expr_shy", "expr_happy", "expr_aroused"], st
    assert st.get("availableDances") == ["d1", "d2"], st
    assert st.get("availablePoses") == ["p1", "p2"], st
    assert st.get("availableRewardScenes") == ["r1", "r2"], st
    assert st.get("availableMiniActions") == ["BreastPressToScreen"], st
    assert st.get("availableTools") == ["Whip"], st
    assert st.get("availableContentModes") == ["Safe", "Sexy", "Adult"], st
    assert st.get("availablePhotoSizes") == ["FullBody"], st

    ev = {"part": "Head", "gesture": "Click", "held": 0.2, "travel": 6, "clicks": 1, "t": 1.0}
    r1 = post(base + "/tick", {"events": [ev], "state": {"expression": "expr_normal", "affectionLevel": 3,
                                                        "affectionPoints": 40}})
    print("tick1 emotion:", r1["emotion"], "actions:", kinds_of(r1["actions"]))
    assert r1["emotion"]["affection"] > 0.3, "affection should rise after head touch"

    actions_all = list(r1["actions"])
    for i in range(30):
        time.sleep(0.25)
        r = post(base + "/tick", {"events": [], "state": {"expression": "expr_normal", "affectionLevel": 3,
                                                          "affectionPoints": 40}})
        if r["actions"]:
            actions_all.extend(r["actions"])
        if any(a.get("kind") == "say" for a in actions_all):
            break
    print("queued actions:", kinds_of(actions_all))
    kinds = kinds_of(actions_all)
    assert "say" in kinds, "LLM say action missing"
    assert any(a.get("kind") == "expression" and a.get("id") == "expr_shy" for a in actions_all) or \
           any(a.get("kind") == "expression" and a.get("id") == "shy" for a in actions_all), \
        "expression action missing: %r" % (actions_all,)
    assert any(a.get("kind") == "dance" and a.get("id") == "d1" for a in actions_all), \
        "dance action missing: %r" % (actions_all,)
    assert any(a.get("kind") == "pose" and a.get("id") == "p1" for a in actions_all), \
        "pose action missing: %r" % (actions_all,)
    assert any(a.get("kind") == "blink" for a in actions_all), "blink action missing"
    assert any(a.get("kind") == "reward_scene" and a.get("id") == "r1" for a in actions_all), \
        "reward_scene action missing: %r" % (actions_all,)
    assert any(a.get("kind") == "tool" and a.get("name") == "Whip" for a in actions_all), \
        "tool action missing: %r" % (actions_all,)
    assert any(a.get("kind") == "mini_action" and a.get("action") == "BreastPressToScreen" for a in actions_all), \
        "mini_action action missing: %r" % (actions_all,)
    assert any(a.get("kind") == "content_mode" and a.get("mode") == "Sexy" for a in actions_all), \
        "content_mode action missing: %r" % (actions_all,)
    assert any(a.get("kind") == "photo" and a.get("size") == "FullBody" for a in actions_all), \
        "photo action missing: %r" % (actions_all,)
    assert not any(a.get("kind") in ("stop_reward", "stop_all") for a in actions_all), \
        "stop flags default false must not emit actions: %r" % (actions_all,)
    print("state after phase1:", {k: v for k, v in get(base + "/state").items() if k != "emotion"})

    reqs = read_mock_log()
    assert len(reqs) >= 1, "mock did not receive any Chat Completions request"
    req = reqs[0]
    assert req["auth"] == "Bearer test-key", "Authorization header wrong: %r" % (req["auth"],)
    assert req["model"] == "mock-model", "model wrong: %r" % (req["model"],)
    assert isinstance(req["messages"], list) and len(req["messages"]) >= 2, "messages missing"
    assert any(m.get("role") == "system" for m in req["messages"]), "system message missing"
    user_msg = [m for m in req["messages"] if m.get("role") == "user"][-1]
    user_payload = json.loads(user_msg["content"])
    assert user_payload.get("available_dances") == ["d1", "d2"], user_payload.get("available_dances")
    assert user_payload.get("available_poses") == ["p1", "p2"], user_payload.get("available_poses")
    assert user_payload.get("available_reward_scenes") == ["r1", "r2"], \
        user_payload.get("available_reward_scenes")
    assert user_payload.get("available_mini_actions") == ["BreastPressToScreen"], \
        user_payload.get("available_mini_actions")
    assert user_payload.get("available_tools") == ["Whip"], user_payload.get("available_tools")
    assert user_payload.get("available_content_modes") == ["Safe", "Sexy", "Adult"], \
        user_payload.get("available_content_modes")
    assert user_payload.get("available_photo_sizes") == ["FullBody"], user_payload.get("available_photo_sizes")
    assert "touch_events" in user_payload, "touch_events missing from LLM payload"
    print("LLM request verified: path=%s auth=%s model=%s msgs=%d" % (
        req["path"], req["auth"], req["model"], len(req["messages"])))

    llm_calls_1 = get(base + "/state")["llm_calls"]
    mock_count_1 = len(reqs)

    # ---------- phase 2: aiMode=false -> no actions at all ----------
    time.sleep(0.5)  # let min_interval pass so an (incorrect) LLM spawn would be due
    big = {"part": "Crotch", "gesture": "Stroke", "held": 2.0, "travel": 400, "clicks": 8, "t": 2.0}
    r2 = post(base + "/tick", {"events": [big], "state": {"expression": "expr_normal", "aiMode": False}})
    print("aiMode=false tick emotion:", r2["emotion"], "actions:", kinds_of(r2["actions"]))
    assert r2["actions"] == [], "aiMode=false must yield no actions, got %r" % (r2["actions"],)
    assert r2["emotion"]["pleasure"] > 0.55 and r2["emotion"]["arousal"] > 0.45, \
        "emotion should still be updated while aiMode=false: %r" % (r2["emotion"],)
    assert r2.get("aiMode") is False

    time.sleep(0.6)
    r2b = post(base + "/tick", {"events": [], "state": {"expression": "expr_normal", "aiMode": False}})
    assert r2b["actions"] == [], "aiMode=false must keep returning no actions, got %r" % (r2b["actions"],)
    time.sleep(0.6)
    r2c = post(base + "/tick", {"events": [], "state": {"expression": "expr_normal", "aiMode": False}})
    assert r2c["actions"] == [], "aiMode=false leaked queued actions: %r" % (r2c["actions"],)
    st2 = get(base + "/state")
    assert st2["llm_calls"] == llm_calls_1, "LLM should not be called while aiMode=false"
    assert len(read_mock_log()) == mock_count_1, "mock received requests while aiMode=false"
    print("aiMode=false verified: no actions, no LLM calls")

    # ---------- phase 3: aiMode=true -> rules + LLM resume ----------
    r3 = post(base + "/tick", {"events": [ev], "state": {"expression": "expr_normal", "aiMode": True}})
    print("aiMode=true tick actions:", kinds_of(r3["actions"]))
    actions_3 = list(r3["actions"])
    for i in range(30):
        time.sleep(0.25)
        r = post(base + "/tick", {"events": [], "state": {"expression": "expr_normal", "aiMode": True}})
        if r["actions"]:
            actions_3.extend(r["actions"])
        if any(a.get("kind") == "say" for a in actions_3) and \
           any(a.get("kind") == "dance" for a in actions_3) and \
           any(a.get("kind") == "pose" for a in actions_3):
            break
    print("aiMode=true queued actions:", kinds_of(actions_3))
    kinds3 = kinds_of(actions_3)
    assert "say" in kinds3, "LLM say missing after aiMode=true"
    assert any(a.get("kind") == "dance" and a.get("id") == "d1" for a in actions_3), \
        "dance missing after aiMode=true: %r" % (actions_3,)
    assert any(a.get("kind") == "pose" and a.get("id") == "p1" for a in actions_3), \
        "pose missing after aiMode=true: %r" % (actions_3,)
    st3 = get(base + "/state")
    assert st3["llm_calls"] > llm_calls_1, "LLM should resume after aiMode=true"
    assert len(read_mock_log()) > mock_count_1, "mock should receive requests after aiMode=true"
    assert st3.get("aiMode") is True
    print("aiMode=true verified: llm_calls=%d" % st3["llm_calls"])

    # ---------- phase 4: reverse validation on the extended action surface ----------
    forbidden = ("reward_scene", "tool", "mini_action", "content_mode", "photo", "stop_reward", "stop_all")

    # Non-empty but mismatched lists: the mock still returns r1/Whip/... and the
    # sidecar must drop every extended value that is not in the allow-list.
    session2 = post(base + "/session", {
        "availableRewardScenes": ["rX"],
        "availableMiniActions": ["OtherMini"],
        "availableTools": ["OtherTool"],
        "availableContentModes": ["Safe"],
        "availablePhotoSizes": ["BustUp"],
    })
    assert session2.get("ok") is True
    llm_calls_before = get(base + "/state")["llm_calls"]
    r4 = post(base + "/tick", {"events": [ev], "state": {"expression": "expr_normal", "aiMode": True}})
    actions_4 = list(r4["actions"])
    for i in range(30):
        time.sleep(0.25)
        r = post(base + "/tick", {"events": [], "state": {"expression": "expr_normal", "aiMode": True}})
        if r["actions"]:
            actions_4.extend(r["actions"])
        if any(a.get("kind") == "say" for a in actions_4):
            break
    assert any(a.get("kind") == "say" for a in actions_4), \
        "LLM say missing in mismatched-list phase: %r" % (actions_4,)
    st4 = get(base + "/state")
    assert st4["llm_calls"] > llm_calls_before, "LLM should be called in mismatched-list phase"
    assert st4.get("availableRewardScenes") == ["rX"], st4
    assert st4.get("availableContentModes") == ["Safe"], st4
    bad = [a for a in actions_4 if a.get("kind") in forbidden]
    assert bad == [], "values outside available* lists must be ignored, got %r" % (bad,)
    print("mismatched-list validation verified: extended actions dropped")

    # Empty lists: the whole extended surface is ignored even though the mock
    # keeps returning r1/Whip/BreastPressToScreen/Sexy/FullBody.
    session3 = post(base + "/session", {
        "availableRewardScenes": [],
        "availableMiniActions": [],
        "availableTools": [],
        "availableContentModes": [],
        "availablePhotoSizes": [],
    })
    assert session3.get("ok") is True
    llm_calls_before = get(base + "/state")["llm_calls"]
    r5 = post(base + "/tick", {"events": [ev], "state": {"expression": "expr_normal", "aiMode": True}})
    actions_5 = list(r5["actions"])
    for i in range(30):
        time.sleep(0.25)
        r = post(base + "/tick", {"events": [], "state": {"expression": "expr_normal", "aiMode": True}})
        if r["actions"]:
            actions_5.extend(r["actions"])
        if any(a.get("kind") == "say" for a in actions_5):
            break
    assert any(a.get("kind") == "say" for a in actions_5), \
        "LLM say missing in empty-list phase: %r" % (actions_5,)
    st5 = get(base + "/state")
    assert st5["llm_calls"] > llm_calls_before, "LLM should be called in empty-list phase"
    assert st5.get("availableRewardScenes") == [] and st5.get("availableTools") == [], st5
    assert st5.get("availablePhotoSizes") == [], st5
    bad = [a for a in actions_5 if a.get("kind") in forbidden]
    assert bad == [], "empty available lists must ignore extended actions, got %r" % (bad,)
    print("empty-list validation verified: extended actions dropped")

    # ---------- phase 5: stop_reward / stop_all flags from the LLM ----------
    try:
        mock.terminate()
        mock.wait(timeout=5)
    except Exception:
        try:
            mock.kill()
        except Exception:
            pass
    time.sleep(0.3)
    env_stop = dict(env)
    env_stop["MOCK_STOP_REWARD"] = "1"
    env_stop["MOCK_STOP_ALL"] = "1"
    mock = subprocess.Popen([sys.executable, os.path.join(HERE, "mock_openai.py"), str(MOCK_PORT), MOCK_LOG],
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8",
                            errors="replace", env=env_stop)
    ready = False
    for _ in range(50):
        try:
            s = socket.create_connection(("127.0.0.1", MOCK_PORT), timeout=0.2)
            s.close()
            ready = True
            break
        except Exception:
            time.sleep(0.1)
    assert ready, "restarted mock did not start"
    r6 = post(base + "/tick", {"events": [ev], "state": {"expression": "expr_normal", "aiMode": True}})
    actions_6 = list(r6["actions"])
    for i in range(40):
        time.sleep(0.25)
        r = post(base + "/tick", {"events": [], "state": {"expression": "expr_normal", "aiMode": True}})
        if r["actions"]:
            actions_6.extend(r["actions"])
        if any(a.get("kind") == "stop_all" for a in actions_6) and any(a.get("kind") == "say" for a in actions_6):
            break
    kinds6 = kinds_of(actions_6)
    assert "say" in kinds6, "LLM say missing in stop-flag phase: %r" % (actions_6,)
    assert any(a.get("kind") == "stop_reward" for a in actions_6), \
        "stop_reward action missing: %r" % (actions_6,)
    assert any(a.get("kind") == "stop_all" for a in actions_6), \
        "stop_all action missing: %r" % (actions_6,)
    print("stop flags verified:", kinds6)

    print("OK: sidecar + mock Chat Completions flow (takeover mode + extended actions) verified")
finally:
    for p in (side, mock):
        try:
            p.terminate()
        except Exception:
            pass
    time.sleep(0.5)
    for p in (side, mock):
        try:
            p.kill()
        except Exception:
            pass
    for path in (STATE_FILE, os.path.join(SIDECAR_DIR, "test_state.json"), MOCK_LOG):
        try:
            if os.path.exists(path):
                os.remove(path)
        except Exception:
            pass
