import subprocess,time,os,shutil,json,urllib.request,re
root=r"H:\F261216R3-rework\ai_emotion"
plug=r"H:\F261216R3-verify\BepInEx\plugins"
side=os.path.join(plug,"DesktopHeart.AIEmotion-sidecar")
os.makedirs(side,exist_ok=True)
shutil.copy2(os.path.join(root,r"plugin\bin\Release\DesktopHeart.AIEmotion.dll"), plug)
shutil.copy2(os.path.join(root,r"sidecar\emotion_server.py"), side)
shutil.copy2(os.path.join(root,r"sidecar\config.json"), side)
for f in ("state_store.json","sidecar.log"):
    p=os.path.join(side,f)
    if os.path.exists(p): os.remove(p)
bc=r"H:\F261216R3-verify\BepInEx\config\com.pinkpenguin.desktopheart.aiemotion.cfg"
t=open(bc,encoding="utf-8").read()
if "SelfTestTouch = true" not in t:
    t += "\n[Debug]\nSelfTestTouch = true\n"; open(bc,"w",encoding="utf-8").write(t)
print("installed; cfg has SelfTestTouch:", "SelfTestTouch = true" in open(bc,encoding="utf-8").read())
bk=r"H:\F261216R3-rework\save_backup"
sdir=os.path.join(os.environ["USERPROFILE"],r"AppData\LocalLow\PinkPenguin\DesktopHeart_(DLsite)")
for f in ("desktop_companion_save.json","desktop_companion_save.json.bak"):
    if os.path.exists(os.path.join(bk,f)): shutil.copy2(os.path.join(bk,f), os.path.join(sdir,f))
lg=r"H:\F261216R3-verify\BepInEx\LogOutput.log"
open(lg,"w",encoding="utf-8").close()
exe=r"H:\F261216R3-verify\DesktopHeart_(DLsite).exe"
r=subprocess.Popen([exe], cwd=os.path.dirname(exe), stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
print("game pid",r.pid,flush=True)
t0=time.time(); ok=False
while time.time()-t0<180:
    time.sleep(4)
    txt=open(lg,encoding="utf-8",errors="replace").read()
    if "AI say shown in dialogue bubble: True" in txt or "AI say shown in dialogue bubble: False" in txt:
        ok=True; break
    if r.poll() is not None: break
print("waited %.0fs done=%s poll=%s"%(time.time()-t0,ok,r.poll()),flush=True)
time.sleep(4)
txt=open(lg,encoding="utf-8",errors="replace").read()
keep=("Harmony","Found ","SelfTest","Session sent","AI say","AI expression","AI pose","AI dance","[AI]","AiMode","Update error","Harmony patch failed","tick failed","Bad reply","AI emotion {")
out=[]
for l in txt.splitlines():
    if any(k in l for k in keep) and len(out)<80:
        out.append(l)
print("=== plugin log ===")
for l in out: print(l)
print("=== sidecar.log ===")
sp=os.path.join(side,"sidecar.log")
print(open(sp,encoding="utf-8",errors="replace").read()[-1500:] if os.path.exists(sp) else "missing")
try:
    print("=== state ===")
    print(urllib.request.urlopen("http://127.0.0.1:8765/state",timeout=4).read().decode()[:500])
except Exception as e: print("state err",e)
if r.poll() is None: subprocess.run(["taskkill","/F","/T","/PID",str(r.pid)],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
time.sleep(0.5)
# restore save
for f in ("desktop_companion_save.json","desktop_companion_save.json.bak"):
    if os.path.exists(os.path.join(bk,f)): shutil.copy2(os.path.join(bk,f), os.path.join(sdir,f))
print("done, save restored")
