#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
DesktopHeart AI Emotion sidecar.
- Receives touch events + game state from the BepInEx plugin over local HTTP.
- Maintains an internal emotion vector (decay + touch impulses).
- Tier-1 rules pick expressions immediately.
- Tier-2 calls an OpenAI-compatible Chat Completions endpoint asynchronously and
  queues the returned actions (say / expression / dance / pose / priority / blink,
  plus the optional reward_scene / tool / mini_action / content_mode / photo /
  stop_reward / stop_all surface, each gated by the plugin's available* lists).
- AI takeover mode: the plugin reports state.aiMode each tick. When aiMode is
  explicitly False the sidecar still updates its emotion state and records touch
  events, but produces no rule/LLM actions and does not start LLM calls.

Only Python stdlib is required.

Usage:
    python emotion_server.py [--config config.json]
"""
import argparse
import copy
import json
import math
import os
import re
import sys
import threading
import time
import traceback
import urllib.error
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlsplit

EMOTION_KEYS = ["valence", "arousal", "affection", "trust", "shyness", "anger", "pain", "pleasure", "fatigue", "energy"]

DEFAULT_CONFIG = {
    "server": {"host": "127.0.0.1", "port": 8765},
    "openai": {
        "api_base": "https://api.openai.com/v1",
        "api_key": "",
        "model": "gpt-4o-mini",
        "temperature": 0.9,
        "max_tokens": 220,
        "max_tokens_field": "max_tokens",
        "timeout_seconds": 30,
        "json_mode": False,
        "extra_body": {},
        "extra_headers": {}
    },
    "llm": {
        "enabled": True,
        "min_interval_seconds": 2.5,
        "history_size": 10,
        "max_events_per_call": 12
    },
    "emotion": {
        "base": {
            "valence": 0.0, "arousal": 0.1, "affection": 0.3, "trust": 0.4, "shyness": 0.1,
            "anger": 0.0, "pain": 0.0, "pleasure": 0.1, "fatigue": 0.0, "energy": 0.8
        },
        "decay_seconds": {
            "valence": 120, "arousal": 45, "affection": 900, "trust": 1200, "shyness": 60,
            "anger": 40, "pain": 30, "pleasure": 40, "fatigue": 300, "energy": 600
        },
        "parts": {
            "Head": {"affection": 0.35, "shyness": 0.18, "valence": 0.12, "pleasure": 0.05},
            "Hair": {"affection": 0.2, "shyness": 0.1, "valence": 0.08},
            "Face": {"affection": 0.25, "shyness": 0.25, "valence": 0.1},
            "Chest": {"arousal": 0.3, "pleasure": 0.25, "shyness": 0.15},
            "Breast": {"arousal": 0.4, "pleasure": 0.35, "shyness": 0.2},
            "Belly": {"arousal": 0.2, "shyness": 0.15, "pleasure": 0.1},
            "Waist": {"arousal": 0.15, "shyness": 0.15},
            "Crotch": {"arousal": 0.5, "pleasure": 0.45, "shyness": 0.2},
            "Buttocks": {"arousal": 0.3, "pleasure": 0.25, "shyness": 0.2},
            "Butt": {"arousal": 0.3, "pleasure": 0.25, "shyness": 0.2},
            "Thigh": {"arousal": 0.2, "pleasure": 0.15, "shyness": 0.15},
            "Leg": {"arousal": 0.1, "pleasure": 0.08, "shyness": 0.12},
            "Hand": {"affection": 0.2, "shyness": 0.1, "pleasure": 0.1},
            "Back": {"affection": 0.15, "shyness": 0.08, "pleasure": 0.08},
            "Arm": {"affection": 0.15, "shyness": 0.1, "pleasure": 0.05}
        },
        "default_part": {"valence": 0.05, "pleasure": 0.05},
        "gestures": {
            "Click": {"arousal": 0.06, "pleasure": 0.05},
            "DoubleClick": {"arousal": 0.08, "pleasure": 0.07, "shyness": 0.03},
            "LongPress": {"affection": 0.05, "shyness": 0.06, "arousal": 0.05},
            "Stroke": {"arousal": 0.1, "pleasure": 0.1, "shyness": 0.05},
            "RapidClick": {"arousal": 0.08, "pleasure": 0.05, "anger": -0.02}
        },
        "scale": {
            "held_seconds_full": 1.5,
            "travel_pixels_full": 300.0,
            "clicks_full": 8,
            "repeat_window_seconds": 8.0,
            "repeat_soft_cap": 8,
            "clamp": 1.0
        }
    },
    "expressions": {
        "keywords": {
            "angry": ["angry", "displeased", "pout", "怒", "anger"],
            "shy": ["shy", "blush", "照", "shy"],
            "happy": ["smile", "happy", "joy", "笑"],
            "aroused": ["aroused", "lewd", "nearclimax", "climax", "兴奋"],
            "tired": ["tired", "exhausted", "sleepy"],
            "surprised": ["surprised", "surprise"]
        }
    },
    "rule_rules": {
        "anger_threshold": 0.55, "shy_threshold": 0.5, "pleasure_threshold": 0.55,
        "fatigue_threshold": 0.65, "rule_cooldown_seconds": 4.0
    },
    "persona": (
        "你是《デスクトップハート》里住在玩家电脑桌面上的那个女孩子，现在处于 AI 接管模式。"
        "玩家对你身体的触摸、手势、强度会实时影响你的内在情绪（好感/兴奋/害羞/疲劳等），情绪也会随时间平复。"
        "此刻说什么、用什么表情、是否跳舞、摆什么姿势，全部由你根据当前情绪和刚发生的触摸自行决定，"
        "不要复述游戏预设台词或照搬旁白，用你自己的口吻自然回应（中文或日文皆可），一句话就够。"
        "动作与表情只能从本次提供的可用列表里选择；列表为空或不想做就不要填。"
    ),
    "state_store": "state_store.json"
}


def deep_merge(base, extra):
    out = copy.deepcopy(base)
    if not isinstance(extra, dict):
        return out
    for k, v in extra.items():
        if isinstance(v, dict) and isinstance(out.get(k), dict):
            out[k] = deep_merge(out[k], v)
        else:
            out[k] = copy.deepcopy(v)
    return out


def ai_mode_flag(value, default=True):
    """Interpret state.aiMode. Only an explicit false-ish value disables AI mode."""
    if value is None:
        return bool(default)
    if isinstance(value, bool):
        return value
    if isinstance(value, (int, float)):
        return value != 0
    if isinstance(value, str):
        return value.strip().lower() not in ("", "0", "false", "no", "off")
    return bool(default)


def clamp(v, lo=-1.0, hi=1.0):
    try:
        v = float(v)
    except Exception:
        return 0.0
    if math.isnan(v) or math.isinf(v):
        return 0.0
    return max(lo, min(hi, v))


def pick_from_list(value, allowed):
    """Return value only when it is a non-empty string present in allowed."""
    if isinstance(value, str) and value and allowed and value in allowed:
        return value
    return None


class EmotionEngine:
    def __init__(self, cfg, base_dir):
        self.cfg = cfg
        self.lock = threading.RLock()
        self.base = {k: float(cfg["emotion"]["base"].get(k, 0.0)) for k in EMOTION_KEYS}
        self.values = dict(self.base)
        self.last_update = time.time()
        self.recent_events = []          # (time, part) for repeat detection
        self.pending_llm_events = []     # events not yet sent to LLM
        self.game_state = {}
        self.available_expressions = []
        self.available_dances = []
        self.available_poses = []
        # Extended action surface reported by the plugin. Each list is only an
        # allow-list: the LLM may pick from it, the sidecar never invents ids.
        self.available_reward_scenes = []
        self.available_mini_actions = []
        self.available_tools = []
        self.available_content_modes = []
        self.available_photo_sizes = []
        self.ai_mode = True             # last reported state.aiMode (default on)
        self.actions_lock = threading.Lock()
        self.pending_actions = []        # queued by LLM thread, drained in /tick
        self.rule_cooldown = {}
        self.history = []                # dialogue history for LLM
        self.llm_busy = False
        self.last_llm_at = 0.0
        self.store_path = os.path.join(base_dir, str(cfg.get("state_store", "state_store.json")))
        self._save_lock = threading.Lock()
        self._last_save = 0.0
        self._load()

    # ---------- persistence ----------
    def _load(self):
        try:
            if os.path.isfile(self.store_path):
                doc = json.load(open(self.store_path, "r", encoding="utf-8-sig"))
                vals = doc.get("emotion", {})
                for k in EMOTION_KEYS:
                    if k in vals:
                        self.values[k] = clamp(vals[k])
                self.history = doc.get("history", [])[-int(self.cfg["llm"].get("history_size", 10)):]
        except Exception as e:
            log("state load failed: %s" % e)

    def _save(self, force=False):
        now = time.time()
        if not force and now - self._last_save < 2.0:
            return
        self._last_save = now
        try:
            data = {"emotion": {k: round(self.values[k], 4) for k in EMOTION_KEYS},
                    "history": self.history[-int(self.cfg["llm"].get("history_size", 10)):],
                    "saved_at": now}
            tmp = self.store_path + ".tmp"
            with open(tmp, "w", encoding="utf-8") as f:
                json.dump(data, f, ensure_ascii=False, indent=2)
            os.replace(tmp, self.store_path)
        except Exception as e:
            log("state save failed: %s" % e)

    # ---------- state ----------
    def decay(self, now):
        dt = max(0.0, min(now - self.last_update, 30.0))
        self.last_update = now
        decay_cfg = self.cfg["emotion"]["decay_seconds"]
        for k in EMOTION_KEYS:
            tau = float(decay_cfg.get(k, 60.0))
            if tau > 0:
                self.values[k] = self.base[k] + (self.values[k] - self.base[k]) * math.exp(-dt / tau)

    def apply_delta(self, delta, gain=1.0):
        for k, v in (delta or {}).items():
            if k in self.values:
                self.values[k] = clamp(self.values[k] + clamp(v, -1.0, 1.0) * gain)

    def apply_events(self, events, now):
        """events: list of dicts with part, gesture, held, travel, clicks, t"""
        self.decay(now)
        scale = self.cfg["emotion"]["scale"]
        parts = self.cfg["emotion"]["parts"]
        gestures = self.cfg["emotion"]["gestures"]
        default_part = self.cfg["emotion"].get("default_part", {})
        repeat_window = float(scale.get("repeat_window_seconds", 8.0))
        soft_cap = float(scale.get("repeat_soft_cap", 8))
        clamp_v = float(scale.get("clamp", 1.0))

        for ev in events or []:
            part = str(ev.get("part", ""))
            gesture = str(ev.get("gesture", ""))
            held = max(0.0, float(ev.get("held", 0.0) or 0.0))
            travel = max(0.0, float(ev.get("travel", 0.0) or 0.0))
            clicks = max(0, int(ev.get("clicks", 0) or 0))

            intensity = 1.0
            fs = float(scale.get("held_seconds_full", 1.5)) or 1.5
            intensity += 0.5 * min(1.0, held / fs)
            fpx = float(scale.get("travel_pixels_full", 300.0)) or 300.0
            intensity += 0.25 * min(1.0, travel / fpx)
            fcl = float(scale.get("clicks_full", 8)) or 8.0
            intensity += 0.15 * min(1.0, clicks / fcl)
            intensity = min(intensity, 2.5)

            part_vec = parts.get(part, default_part)
            gest_vec = gestures.get(gesture, {})
            vec = {}
            for src in (part_vec, gest_vec):
                for k, v in src.items():
                    if k in self.values:
                        vec[k] = vec.get(k, 0.0) + float(v)
            for k, v in vec.items():
                self.values[k] = clamp(self.values[k] + v * intensity, -clamp_v, clamp_v)

            # repeated touches on the same spot -> overstimulation
            self.recent_events.append((now, part))
            self.recent_events = [(t, p) for (t, p) in self.recent_events if now - t <= repeat_window]
            same = sum(1 for (t, p) in self.recent_events if p == part)
            if same > soft_cap:
                over = min(1.0, (same - soft_cap) / max(1.0, soft_cap))
                self.values["fatigue"] = clamp(self.values["fatigue"] + 0.08 * over, -clamp_v, clamp_v)
                self.values["valence"] = clamp(self.values["valence"] - 0.05 * over, -clamp_v, clamp_v)
                self.values["anger"] = clamp(self.values["anger"] + 0.03 * over, -clamp_v, clamp_v)

            # queue for the LLM (bounded)
            self.pending_llm_events.append(ev)
            max_ev = int(self.cfg["llm"].get("max_events_per_call", 12))
            if len(self.pending_llm_events) > max_ev:
                self.pending_llm_events = self.pending_llm_events[-max_ev:]

        self._save()

    def snapshot(self):
        return {k: round(clamp(self.values[k]), 3) for k in EMOTION_KEYS}

    # ---------- expression picking ----------
    def pick_expression(self, mood_key):
        kws = self.cfg["expressions"]["keywords"].get(mood_key, [])
        avail = list(self.available_expressions or [])
        if not avail:
            return None
        low = [(e, e.lower()) for e in avail]
        for kw in kws:
            kwl = kw.lower()
            for orig, lowid in low:
                if kwl in lowid:
                    return orig
        return None

    # ---------- rule tier ----------
    def rule_actions(self, now):
        """Threshold-based immediate expression switching. Returns actions."""
        actions = []
        rules = self.cfg.get("rule_rules", {})
        cooldown = float(rules.get("rule_cooldown_seconds", 4.0))
        candidates = [
            ("angry", "anger", float(rules.get("anger_threshold", 0.55))),
            ("shy", "shyness", float(rules.get("shy_threshold", 0.5))),
            ("tired", "fatigue", float(rules.get("fatigue_threshold", 0.65))),
        ]
        v = self.values
        if v["pleasure"] >= float(rules.get("pleasure_threshold", 0.55)) and v["arousal"] >= 0.45:
            candidates.append(("aroused", "pleasure", float(rules.get("pleasure_threshold", 0.55))))
        if v["valence"] >= 0.45 and v["arousal"] < 0.35:
            candidates.append(("happy", "valence", 0.45))
        if v["valence"] <= -0.45:
            candidates.append(("angry", "valence", -0.45))

        for mood_key, dim, threshold in candidates:
            if (dim == "valence" and threshold < 0 and self.values[dim] > threshold):
                continue
            if self.values[dim] < threshold:
                continue
            until = self.rule_cooldown.get(mood_key, 0.0)
            if now < until:
                continue
            expr = self.pick_expression(mood_key)
            if expr:
                actions.append({"kind": "expression", "id": expr, "seconds": 3.5})
                self.rule_cooldown[mood_key] = now + cooldown
        return actions

    # ---------- queue ----------
    def enqueue_actions(self, actions):
        if not actions:
            return
        with self.actions_lock:
            self.pending_actions.extend(actions)
            if len(self.pending_actions) > 24:
                self.pending_actions = self.pending_actions[-24:]

    def drain_actions(self):
        with self.actions_lock:
            acts = self.pending_actions
            self.pending_actions = []
        return acts


# ---------- OpenAI compatible client ----------
def normalize_chat_url(api_base):
    base = (api_base or "").strip().rstrip("/")
    if not base:
        raise ValueError("openai.api_base is empty")
    if base.endswith("/chat/completions"):
        return base
    path = urlsplit(base).path
    if path in ("", "/"):
        return base + "/v1/chat/completions"
    if base.endswith("/v1"):
        return base + "/chat/completions"
    return base + "/chat/completions"


def _content_to_text(content):
    if isinstance(content, str):
        return content
    if isinstance(content, list):
        parts = []
        for p in content:
            if isinstance(p, dict) and "text" in p:
                parts.append(str(p["text"]))
            elif isinstance(p, str):
                parts.append(p)
        return "".join(parts)
    return str(content or "")


def chat_completions(cfg, messages):
    oai = cfg["openai"]
    url = normalize_chat_url(oai.get("api_base", ""))
    body = {
        "model": oai.get("model", "gpt-4o-mini"),
        "messages": messages,
        "temperature": float(oai.get("temperature", 0.9)),
    }
    mtf = oai.get("max_tokens_field", "max_tokens")
    if oai.get("max_tokens"):
        body[mtf] = int(oai["max_tokens"])
    if oai.get("json_mode"):
        body["response_format"] = {"type": "json_object"}
    extra = oai.get("extra_body") or {}
    if isinstance(extra, dict):
        body.update(extra)

    headers = {"Content-Type": "application/json", "Accept": "application/json"}
    key = (oai.get("api_key") or "").strip()
    if key:
        headers["Authorization"] = "Bearer " + key
    eh = oai.get("extra_headers") or {}
    if isinstance(eh, dict):
        for k, v in eh.items():
            headers[str(k)] = str(v)

    data = json.dumps(body, ensure_ascii=False).encode("utf-8")
    req = urllib.request.Request(url, data=data, headers=headers, method="POST")
    timeout = float(oai.get("timeout_seconds", 30))
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            raw = resp.read().decode("utf-8", errors="replace")
    except urllib.error.HTTPError as e:
        detail = ""
        try:
            detail = e.read().decode("utf-8", errors="replace")[:500]
        except Exception:
            pass
        raise RuntimeError("HTTP %s from %s: %s" % (e.code, url, detail))
    except urllib.error.URLError as e:
        raise RuntimeError("URLError %s: %s" % (url, e))

    try:
        doc = json.loads(raw)
        content = doc["choices"][0]["message"]["content"]
        return _content_to_text(content)
    except Exception as e:
        raise RuntimeError("bad Chat Completions response: %s | body=%s" % (e, raw[:400]))


# ---------- JSON extraction from model output ----------
def extract_json(text):
    text = (text or "").strip()
    if not text:
        return None
    # strip markdown fences and thinking blocks
    text = re.sub(r"^```(?:json)?\s*", "", text, flags=re.I)
    text = re.sub(r"\s*```$", "", text)
    try:
        return json.loads(text)
    except Exception:
        pass
    start = text.find("{")
    end = text.rfind("}")
    if start >= 0 and end > start:
        try:
            return json.loads(text[start:end + 1])
        except Exception:
            return None
    return None


class App:
    def __init__(self, cfg, base_dir):
        self.cfg = cfg
        self.base_dir = base_dir
        self.engine = EmotionEngine(cfg, base_dir)
        self.llm_thread_lock = threading.Lock()
        self.last_llm_error = ""
        self.llm_calls = 0

    # ---------- LLM ----------
    def _spawn_llm_if_due(self):
        llm_cfg = self.cfg["llm"]
        if not llm_cfg.get("enabled", True):
            return
        with self.engine.lock:
            if not self.engine.ai_mode:
                return
            if self.engine.llm_busy:
                return
            now = time.time()
            if now - self.engine.last_llm_at < float(llm_cfg.get("min_interval_seconds", 2.5)):
                return
            if not self.engine.pending_llm_events:
                return
            events = self.engine.pending_llm_events[-int(llm_cfg.get("max_events_per_call", 12)):]
            self.engine.pending_llm_events = []
            self.engine.llm_busy = True
            snap = self.engine.snapshot()
            game = dict(self.engine.game_state)
            avail = list(self.engine.available_expressions)
            dances = list(self.engine.available_dances)
            poses = list(self.engine.available_poses)
            reward_scenes = list(self.engine.available_reward_scenes)
            mini_actions = list(self.engine.available_mini_actions)
            tools = list(self.engine.available_tools)
            content_modes = list(self.engine.available_content_modes)
            photo_sizes = list(self.engine.available_photo_sizes)
            history = list(self.engine.history)

        t = threading.Thread(
            target=self._llm_worker,
            args=(events, snap, game, avail, history, dances, poses,
                  reward_scenes, mini_actions, tools, content_modes, photo_sizes),
            daemon=True)
        t.start()

    def _build_messages(self, events, snap, game, avail, history, dances=None, poses=None,
                        reward_scenes=None, mini_actions=None, tools=None,
                        content_modes=None, photo_sizes=None):
        persona = self.cfg.get("persona", "")
        dances = dances or []
        poses = poses or []
        reward_scenes = reward_scenes or []
        mini_actions = mini_actions or []
        tools = tools or []
        content_modes = content_modes or []
        photo_sizes = photo_sizes or []
        fmt = (
            '你是本轮 AI 接管的唯一决策者：自己决定此刻说什么、用什么表情、是否跳舞、摆什么姿势。'
            '只输出一个 JSON 对象，不要任何额外文字。格式：'
            '{"emotion_delta":{"valence":0.0,"arousal":0.0,"affection":0.0,"trust":0.0,"shyness":0.0,"anger":0.0,"pain":0.0,"pleasure":0.0,"fatigue":0.0,"energy":0.0},'
            '"say":"一句简短回应","expression":"可用表情ID或null","dance":"可用舞蹈ID或null","pose":"可用姿势ID或null",'
            '"seconds":3.0,"priority":false,"blink":false,'
            '"reward_scene":null,"tool":null,"mini_action":null,"content_mode":null,"photo":null,'
            '"stop_reward":false,"stop_all":false}。'
            'emotion_delta 每项在 -1..1，只需填写要变化的项。'
            'say 必须是你此刻自己想说的话，不要复述游戏预设台词；用当前情绪的口吻。'
            'expression 必须取自 available_expressions 列表或 null；dance 必须取自 available_dances 列表或 null；'
            'pose 必须取自 available_poses 列表或 null；对应列表为空时该字段填 null。'
            'reward_scene 是 H 奖励场景ID，必须取自 available_reward_scenes 列表或 null；'
            'tool 是成人道具/互动开关名，必须取自 available_tools 列表或 null；'
            'mini_action 是迷你动作名，必须取自 available_mini_actions 列表或 null；'
            'content_mode 可切换内容模式(Safe/Sexy/Adult)，必须取自 available_content_modes 列表或 null；'
            'photo 是拍照尺寸，必须取自 available_photo_sizes 列表或 null；'
            '对应列表为空时该字段填 null。'
            'stop_reward=true 表示结束当前的 H 奖励场景；stop_all=true 表示停止全部动作(H场景/舞蹈/姿势)。'
            'reward_scene/tool/mini_action/content_mode/photo/stop_reward/stop_all 只有当前情绪和互动确实合适时才用，'
            '默认填 null/false；不要每次反应都重复套用。'
            'dance/pose 只在当前互动明显需要（例如想跳舞、要摆姿势配合气氛）时才填，普通的一次触摸通常填 null，避免每次反应都套同一个预设动作。'
            'priority=true 表示该表情会持续到被替换。'
        )
        system = persona + "\n" + fmt
        payload = {
            "now": round(time.time(), 3),
            "emotion": snap,
            "game": game,
            "touch_events": events,
            "available_expressions": avail[:80],
            "available_dances": dances[:80],
            "available_poses": poses[:80],
            "available_reward_scenes": reward_scenes[:80],
            "available_mini_actions": mini_actions[:80],
            "available_tools": tools[:80],
            "available_content_modes": content_modes[:80],
            "available_photo_sizes": photo_sizes[:80],
            "notes": (
                "touch_events 是玩家刚才对角色真实身体部位(Game 中的字符名)的触摸，game 是当前游戏状态。"
                "请以接管者的身份自行决定：更新情绪，自己说一句话，自己选表情/舞蹈/姿势，"
                "并在合适时决定 H 场景、成人道具、迷你动作、内容模式、拍照或停止动作。"
                "可用列表有限时只能从中选择；没有合适项就填 null/false。"
            )
        }
        messages = [{"role": "system", "content": system}]
        for h in history[-int(self.cfg["llm"].get("history_size", 10)):]:
            messages.append(h)
        messages.append({"role": "user", "content": json.dumps(payload, ensure_ascii=False)})
        return messages

    def _llm_worker(self, events, snap, game, avail, history, dances=None, poses=None,
                    reward_scenes=None, mini_actions=None, tools=None,
                    content_modes=None, photo_sizes=None):
        ok = False
        try:
            dances = list(dances or [])
            poses = list(poses or [])
            reward_scenes = list(reward_scenes or [])
            mini_actions = list(mini_actions or [])
            tools = list(tools or [])
            content_modes = list(content_modes or [])
            photo_sizes = list(photo_sizes or [])
            messages = self._build_messages(
                events, snap, game, avail, history, dances, poses,
                reward_scenes, mini_actions, tools, content_modes, photo_sizes)
            text = chat_completions(self.cfg, messages)
            doc = extract_json(text)
            self.llm_calls += 1
            if not isinstance(doc, dict):
                raise RuntimeError("model did not return a JSON object: %r" % (text[:300],))
            actions = []
            with self.engine.lock:
                self.engine.decay(time.time())
                delta = doc.get("emotion_delta")
                if isinstance(delta, dict):
                    self.engine.apply_delta(delta)
                safe_delta = {k: clamp(v) for k, v in (delta or {}).items() if k in self.engine.values}
                say = doc.get("say")
                if say:
                    say = str(say).strip()[:500]
                    actions.append({"kind": "say", "text": say})
                expr = doc.get("expression")
                if expr and (not avail or expr in avail):
                    seconds = clamp(doc.get("seconds", 3.0), 0.5, 30.0)
                    if bool(doc.get("priority", False)):
                        actions.append({"kind": "priority", "id": expr, "seconds": seconds})
                    else:
                        actions.append({"kind": "expression", "id": expr, "seconds": seconds})
                dance = doc.get("dance")
                if isinstance(dance, str) and dance and dances and dance in dances:
                    actions.append({"kind": "dance", "id": dance})
                pose = doc.get("pose")
                if isinstance(pose, str) and pose and poses and pose in poses:
                    actions.append({"kind": "pose", "id": pose})
                if doc.get("blink"):
                    actions.append({"kind": "blink"})
                # Extended action surface: every pick must hit the corresponding
                # allow-list snapshot captured when the LLM call was spawned.
                # Unknown values or empty lists are ignored, never forwarded.
                reward_scene = pick_from_list(doc.get("reward_scene"), reward_scenes)
                if reward_scene:
                    actions.append({"kind": "reward_scene", "id": reward_scene})
                tool = pick_from_list(doc.get("tool"), tools)
                if tool:
                    actions.append({"kind": "tool", "name": tool})
                mini_action = pick_from_list(doc.get("mini_action"), mini_actions)
                if mini_action:
                    actions.append({"kind": "mini_action", "action": mini_action})
                content_mode = pick_from_list(doc.get("content_mode"), content_modes)
                if content_mode:
                    actions.append({"kind": "content_mode", "mode": content_mode})
                photo = pick_from_list(doc.get("photo"), photo_sizes)
                if photo:
                    actions.append({"kind": "photo", "size": photo})
                stop_reward = doc.get("stop_reward") is True
                if stop_reward:
                    actions.append({"kind": "stop_reward"})
                stop_all = doc.get("stop_all") is True
                if stop_all:
                    actions.append({"kind": "stop_all"})
                # keep compact history (assistant reply only, not the huge system prompt)
                self.engine.history.append({"role": "user", "content": json.dumps(
                    {"emotion": snap, "touch_events": events}, ensure_ascii=False)})
                self.engine.history.append({"role": "assistant", "content": json.dumps(
                    {"emotion_delta": safe_delta, "say": say or "",
                     "expression": expr if isinstance(expr, str) else None,
                     "dance": dance if isinstance(dance, str) else None,
                     "pose": pose if isinstance(pose, str) else None,
                     "reward_scene": reward_scene,
                     "tool": tool,
                     "mini_action": mini_action,
                     "content_mode": content_mode,
                     "photo": photo,
                     "stop_reward": stop_reward,
                     "stop_all": stop_all},
                    ensure_ascii=False)})
                self.engine.history = self.engine.history[-int(self.cfg["llm"].get("history_size", 10)):]
            if self.engine.ai_mode:
                self.engine.enqueue_actions(actions)
            ok = True
            log("LLM ok: actions=%d say=%r" % (len(actions), (doc.get("say") or "")[:80]))
        except Exception as e:
            self.last_llm_error = str(e)
            log("LLM error: %s" % e)
        finally:
            with self.engine.lock:
                self.engine.llm_busy = False
                if ok:
                    self.engine.last_llm_at = time.time()
                else:
                    # back off on error so a failing endpoint does not hammer
                    self.engine.last_llm_at = time.time() + 3.0
                self.engine._save()


APP = None
LOG_PATH = None


def log(msg):
    line = "[%s] %s" % (time.strftime("%Y-%m-%d %H:%M:%S"), msg)
    try:
        if LOG_PATH:
            with open(LOG_PATH, "a", encoding="utf-8") as f:
                f.write(line + "\n")
    except Exception:
        pass
    try:
        sys.stderr.write(line + "\n")
        sys.stderr.flush()
    except Exception:
        pass


class Handler(BaseHTTPRequestHandler):
    server_version = "DesktopHeartAI/1.0"

    def log_message(self, fmt, *args):
        pass

    def _read_json(self):
        try:
            n = int(self.headers.get("Content-Length", "0") or "0")
        except Exception:
            n = 0
        raw = self.rfile.read(n) if n > 0 else b""
        if not raw:
            return {}
        try:
            return json.loads(raw.decode("utf-8", errors="replace"))
        except Exception:
            return {}

    def _send(self, code, obj):
        data = json.dumps(obj, ensure_ascii=False).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        try:
            self.wfile.write(data)
        except Exception:
            pass

    def do_GET(self):
        try:
            if self.path.startswith("/health"):
                self._send(200, {"ok": True, "llm_enabled": bool(APP.cfg["llm"].get("enabled", True)),
                                 "llm_busy": bool(APP.engine.llm_busy), "llm_calls": APP.llm_calls,
                                 "last_llm_error": APP.last_llm_error})
            elif self.path.startswith("/state"):
                with APP.engine.lock:
                    self._send(200, {"emotion": APP.engine.snapshot(),
                                     "availableExpressions": APP.engine.available_expressions[:80],
                                     "availableDances": APP.engine.available_dances[:80],
                                     "availablePoses": APP.engine.available_poses[:80],
                                     "availableRewardScenes": APP.engine.available_reward_scenes[:80],
                                     "availableMiniActions": APP.engine.available_mini_actions[:80],
                                     "availableTools": APP.engine.available_tools[:80],
                                     "availableContentModes": APP.engine.available_content_modes[:80],
                                     "availablePhotoSizes": APP.engine.available_photo_sizes[:80],
                                     "aiMode": APP.engine.ai_mode,
                                     "llm_busy": APP.engine.llm_busy, "llm_calls": APP.llm_calls,
                                     "last_llm_error": APP.last_llm_error})
            else:
                self._send(404, {"error": "not found"})
        except Exception as e:
            self._send(500, {"error": str(e)})

    def do_POST(self):
        try:
            if self.path.startswith("/session"):
                body = self._read_json()
                if not isinstance(body, dict):
                    body = {}
                ids = body.get("availableExpressions")
                dance_ids = body.get("availableDances")
                pose_ids = body.get("availablePoses")
                reward_scene_ids = body.get("availableRewardScenes")
                mini_action_ids = body.get("availableMiniActions")
                tool_names = body.get("availableTools")
                content_mode_ids = body.get("availableContentModes")
                photo_size_ids = body.get("availablePhotoSizes")
                with APP.engine.lock:
                    if isinstance(ids, list):
                        APP.engine.available_expressions = [str(x) for x in ids if x]
                    if isinstance(dance_ids, list):
                        APP.engine.available_dances = [str(x) for x in dance_ids if x]
                    if isinstance(pose_ids, list):
                        APP.engine.available_poses = [str(x) for x in pose_ids if x]
                    if isinstance(reward_scene_ids, list):
                        APP.engine.available_reward_scenes = [str(x) for x in reward_scene_ids if x]
                    if isinstance(mini_action_ids, list):
                        APP.engine.available_mini_actions = [str(x) for x in mini_action_ids if x]
                    if isinstance(tool_names, list):
                        APP.engine.available_tools = [str(x) for x in tool_names if x]
                    if isinstance(content_mode_ids, list):
                        APP.engine.available_content_modes = [str(x) for x in content_mode_ids if x]
                    if isinstance(photo_size_ids, list):
                        APP.engine.available_photo_sizes = [str(x) for x in photo_size_ids if x]
                    counts = (len(APP.engine.available_expressions),
                              len(APP.engine.available_dances), len(APP.engine.available_poses),
                              len(APP.engine.available_reward_scenes),
                              len(APP.engine.available_mini_actions),
                              len(APP.engine.available_tools),
                              len(APP.engine.available_content_modes),
                              len(APP.engine.available_photo_sizes))
                log("session: expressions=%d dances=%d poses=%d reward_scenes=%d mini_actions=%d "
                    "tools=%d content_modes=%d photo_sizes=%d" % counts)
                self._send(200, {"ok": True,
                                 "expressions": counts[0], "dances": counts[1], "poses": counts[2],
                                 "rewardScenes": counts[3], "miniActions": counts[4],
                                 "tools": counts[5], "contentModes": counts[6],
                                 "photoSizes": counts[7]})
            elif self.path.startswith("/tick"):
                body = self._read_json()
                if not isinstance(body, dict):
                    body = {}
                now = time.time()
                events = body.get("events") if isinstance(body.get("events"), list) else []
                gstate = body.get("state") if isinstance(body.get("state"), dict) else {}
                ai_on = ai_mode_flag(gstate.get("aiMode"), default=True)
                with APP.engine.lock:
                    APP.engine.ai_mode = ai_on
                    APP.engine.game_state = gstate
                    APP.engine.apply_events(events, now)
                    if ai_on:
                        immediate = APP.engine.rule_actions(now)
                    else:
                        immediate = []
                    snap = APP.engine.snapshot()
                if ai_on:
                    APP._spawn_llm_if_due()
                    actions = APP.engine.drain_actions()
                else:
                    # Keep emotion + event recording, but drop stale queued actions so nothing
                    # fires when takeover mode is switched back on.
                    APP.engine.drain_actions()
                    actions = []
                self._send(200, {"actions": actions + immediate, "emotion": snap, "aiMode": ai_on})
            elif self.path.startswith("/reset"):
                with APP.engine.lock:
                    APP.engine.values = dict(APP.engine.base)
                    APP.engine.pending_llm_events = []
                    APP.engine.rule_cooldown = {}
                    APP.engine.history = []
                APP.engine.drain_actions()
                self._send(200, {"ok": True})
            else:
                self._send(404, {"error": "not found"})
        except Exception as e:
            log("handler error: %s\n%s" % (e, traceback.format_exc()))
            self._send(500, {"error": str(e)})


def load_config(path):
    cfg = copy.deepcopy(DEFAULT_CONFIG)
    if path and os.path.isfile(path):
        with open(path, "r", encoding="utf-8-sig") as f:
            cfg = deep_merge(cfg, json.load(f))
    # environment overrides (convenient for secrets)
    if os.environ.get("OPENAI_API_KEY"):
        cfg["openai"]["api_key"] = os.environ["OPENAI_API_KEY"]
    if os.environ.get("OPENAI_BASE_URL"):
        cfg["openai"]["api_base"] = os.environ["OPENAI_BASE_URL"]
    if os.environ.get("OPENAI_MODEL"):
        cfg["openai"]["model"] = os.environ["OPENAI_MODEL"]
    return cfg


def main():
    global APP, LOG_PATH
    ap = argparse.ArgumentParser()
    ap.add_argument("--config", default=None, help="path to config.json")
    ap.add_argument("--port", type=int, default=None, help="override server.port")
    args = ap.parse_args()

    base_dir = os.path.dirname(os.path.abspath(__file__))
    cfg_path = args.config or os.path.join(base_dir, "config.json")
    cfg = load_config(cfg_path)
    if args.port:
        cfg["server"]["port"] = args.port
    LOG_PATH = os.path.join(base_dir, "sidecar.log")

    app = App(cfg, base_dir)
    APP = app
    host = cfg["server"].get("host", "127.0.0.1")
    port = int(cfg["server"].get("port", 8765))
    httpd = ThreadingHTTPServer((host, port), Handler)
    httpd.daemon_threads = True
    log("sidecar listening on http://%s:%d (config=%s, llm=%s, api_base=%s, model=%s)" % (
        host, port, cfg_path, cfg["llm"].get("enabled", True), cfg["openai"].get("api_base"), cfg["openai"].get("model")))
    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        with app.engine.lock:
            app.engine._save(force=True)
        httpd.server_close()


if __name__ == "__main__":
    main()
