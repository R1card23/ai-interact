#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""Build a Ghidra decompile worklist (address<TAB>class<TAB>method) from the REA IL2CPP evidence JSON.
Usage:
  python make_ghidra_worklist.py -o worklist.tsv --classes CharacterTouchController,CharacterReactionController
  python make_ghidra_worklist.py -o worklist.tsv --class-regex "^Character(Touch|Reaction|Expression)"
  python make_ghidra_worklist.py -o worklist.tsv --seeds ghidra_seeds.txt --classes CamemraMover
  python make_ghidra_worklist.py -o worklist.tsv --all-game --max-functions 2000
Notes: address = image_base + rva (image_base from evidence, 0x180000000 for GameAssembly.dll).
       Methods sharing one native body are de-duplicated by address (first owner/name wins).
"""
import argparse, json, re, sys

ap = argparse.ArgumentParser()
ap.add_argument("--evidence", default=r"H:\F261216R3-rework\evidence\F261216R3-il2cpp-evidence.json")
ap.add_argument("-o", "--output", required=True)
ap.add_argument("--classes", default="", help="comma separated exact class names")
ap.add_argument("--class-regex", default="", help="regex on class name")
ap.add_argument("--seeds", default="", help="optional existing seeds file: 0xADDR<TAB>function<TAB>Class$$Method")
ap.add_argument("--all-game", action="store_true", help="every DesktopCompanionMvp method (huge)")
ap.add_argument("--include-compiler", action="store_true", help="keep .ctor/.cctor/<...> methods")
ap.add_argument("--max-functions", type=int, default=0)
a = ap.parse_args()

ev = json.load(open(a.evidence, encoding="utf-16"))["data"]["normalized_result"]
types, methods, addrs = ev["types"], ev["methods"], ev["method_addresses"]
base = int(str(ev.get("binary", {}).get("image_base", "0x180000000")), 16)
want = {c.strip() for c in a.classes.split(",") if c.strip()}
rx = re.compile(a.class_regex) if a.class_regex else None
seed_ok = None
if a.seeds:
    seed_ok = set()
    for line in open(a.seeds, encoding="utf-8", errors="replace"):
        p = line.strip().split("\t")
        if len(p) >= 3: seed_ok.add(int(p[0], 16))

seen = set(); rows = []
def add(addr, cls, name):
    if addr in seen: return
    seen.add(addr); rows.append((addr, cls, name))

for t in types:
    nm = t["name"]
    if not (a.all_game or (want and nm in want) or (rx and rx.search(nm))):
        continue
    if not a.all_game and t["namespace"] not in ("DesktopCompanionMvp", ""):
        continue
    st, mc = t["method_start"], t["method_count"]
    if mc <= 0 or st < 0: continue
    for mi in range(st, st + mc):
        m = methods[mi]
        if not a.include_compiler and (m["name"].startswith("<") or m["name"] in (".ctor", ".cctor")):
            continue
        ad = addrs[mi]
        if ad["state"] != "code" or ad["rva"] is None: continue
        va = base + int(str(ad["rva"]), 16)
        if seed_ok is not None and va not in seed_ok: continue
        add(va, nm, m["name"])

rows.sort()
if a.max_functions > 0: rows = rows[:a.max_functions]
with open(a.output, "w", encoding="utf-8", newline="") as f:
    f.write("address\tclass\tmethod\n")
    for va, c, n in rows:
        f.write(f"0x{va:x}\t{c}\t{n}\n")
print(f"worklist: {len(rows)} unique functions -> {a.output}")
