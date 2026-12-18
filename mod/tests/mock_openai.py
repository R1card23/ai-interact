#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Mock OpenAI-compatible server used to verify the sidecar end to end.

Usage:
    python mock_openai.py [PORT] [LOG_PATH]

LOG_PATH (or env MOCK_OPENAI_LOG) receives one JSON line per request with
{"path", "auth", "model", "messages", "body"} so tests can assert on the
outgoing Chat Completions request.
"""
import json
import os
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

LOG_PATH = None


def _env_str(name):
    """Optional string field: unset/empty -> None (so JSON carries null)."""
    value = os.environ.get(name)
    if value is None:
        return None
    value = value.strip()
    return value or None


def _env_bool(name):
    """Optional boolean field: truthy env value -> True, unset/empty -> False."""
    value = os.environ.get(name, "")
    return value.strip().lower() not in ("", "0", "false", "no", "off")


def _record(entry):
    if not LOG_PATH:
        return
    try:
        with open(LOG_PATH, "a", encoding="utf-8") as f:
            f.write(json.dumps(entry, ensure_ascii=False) + "\n")
    except Exception:
        pass


class H(BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):
        pass

    def do_POST(self):
        n = int(self.headers.get("Content-Length", "0") or "0")
        raw = self.rfile.read(n)
        try:
            body = json.loads(raw.decode("utf-8"))
        except Exception:
            body = {}
        auth = self.headers.get("Authorization")
        _record({"path": self.path, "auth": auth, "model": body.get("model"),
                 "messages": body.get("messages", []), "body": body})
        print("MOCK GOT", self.path, "auth=", auth,
              "model=", body.get("model"), "msgs=", len(body.get("messages", [])), flush=True)
        content = json.dumps({
            "emotion_delta": {"shyness": 0.15, "affection": 0.1},
            "say": "もう、そこばっかり触らないで…",
            "expression": os.environ.get("MOCK_OPENAI_EXPRESSION", "expr_shy"),
            "dance": os.environ.get("MOCK_OPENAI_DANCE", "d1"),
            "pose": os.environ.get("MOCK_OPENAI_POSE", "p1"),
            "seconds": 3.5,
            "priority": False,
            "blink": True,
            "reward_scene": _env_str("MOCK_REWARD_SCENE"),
            "tool": _env_str("MOCK_TOOL"),
            "mini_action": _env_str("MOCK_MINI_ACTION"),
            "content_mode": _env_str("MOCK_CONTENT_MODE"),
            "photo": _env_str("MOCK_PHOTO"),
            "stop_reward": _env_bool("MOCK_STOP_REWARD"),
            "stop_all": _env_bool("MOCK_STOP_ALL"),
        }, ensure_ascii=False)
        out = {"id": "chatcmpl-mock", "object": "chat.completion",
               "choices": [{"index": 0, "message": {"role": "assistant", "content": content},
                            "finish_reason": "stop"}]}
        data = json.dumps(out, ensure_ascii=False).encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)


if __name__ == "__main__":
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 18999
    LOG_PATH = os.environ.get("MOCK_OPENAI_LOG")
    if len(sys.argv) > 2 and sys.argv[2]:
        LOG_PATH = sys.argv[2]
    if LOG_PATH:
        try:
            if os.path.exists(LOG_PATH):
                os.remove(LOG_PATH)
        except Exception:
            pass
    ThreadingHTTPServer(("127.0.0.1", port), H).serve_forever()
