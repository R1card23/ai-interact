import json,subprocess,sys,time,urllib.request,os
side=r"H:\F261216R3-rework\ai_emotion\sidecar\emotion_server.py"
cfg=r"H:\F261216R3-rework\ai_emotion\sidecar\config.json"
base="http://127.0.0.1:8765"
def post(path,obj):
    req=urllib.request.Request(base+path,data=json.dumps(obj,ensure_ascii=False).encode("utf-8"),headers={"Content-Type":"application/json"})
    with urllib.request.urlopen(req,timeout=10) as r: return json.loads(r.read().decode())
def get(path):
    with urllib.request.urlopen(base+path,timeout=10) as r: return json.loads(r.read().decode())
p=subprocess.Popen([sys.executable,side,"--config",cfg],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
try:
    for _ in range(60):
        try:
            h=get("/health"); break
        except Exception: time.sleep(0.25)
    print("health:",h)
    avail=["Normal","Smile","Blush","Surprise","Displeased","Seductive","Aroused","Shy","Surprised","LewdWeak","Lewd","LewdStrong","NearClimax","Climax","Exhausted"]
    print("session:",post("/session",{"availableExpressions":avail,"availableDances":[],"availablePoses":["p1"],"currentExpression":"Normal"}))
    r=post("/tick",{"events":[{"part":"Breast","gesture":"Stroke","held":0.8,"travel":120,"clicks":1,"t":1.0}],"state":{"expression":"Normal","affectionLevel":20,"affectionPoints":9652,"aiMode":True}})
    print("tick1 emotion:",r["emotion"],"actions:",r["actions"])
    acts=[]
    for i in range(40):
        time.sleep(0.5)
        r=post("/tick",{"events":[],"state":{"expression":"Normal","affectionLevel":20,"affectionPoints":9652,"aiMode":True}})
        acts+=r["actions"]
        st=get("/state")
        if any(a.get("kind")=="say" for a in acts) and not st.get("llm_busy"): break
    print("LLM actions1:",json.dumps(acts,ensure_ascii=False))
    print("state:",json.dumps(get("/state"),ensure_ascii=False))
    # second interaction: head pat after waiting
    time.sleep(1.6)
    r=post("/tick",{"events":[{"part":"Head","gesture":"Click","held":0.1,"travel":3,"clicks":1,"t":2.0}],"state":{"expression":"Normal","affectionLevel":20,"affectionPoints":9652,"aiMode":True}})
    acts2=[]
    for i in range(40):
        time.sleep(0.5)
        r=post("/tick",{"events":[],"state":{"expression":"Normal","affectionLevel":20,"affectionPoints":9652,"aiMode":True}})
        acts2+=r["actions"]
        st=get("/state")
        if any(a.get("kind")=="say" for a in acts2) and not st.get("llm_busy"): break
    print("LLM actions2:",json.dumps(acts2,ensure_ascii=False))
    print("final state:",json.dumps(get("/state"),ensure_ascii=False)[:400])
finally:
    p.terminate(); time.sleep(0.5)
    try: p.kill()
    except Exception: pass
