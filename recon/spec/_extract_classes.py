import re, sys, pathlib
src = pathlib.Path(r"H:\F261216R3-rework\recon\decompiled\il2cppdumper\dump.cs").read_text(encoding="utf-8", errors="replace")
names = sys.argv[1:]
out = []
for name in names:
    pat = re.compile(r"^(?:public |internal |private |protected |static |sealed |abstract |readonly |unsafe )*(?:class|struct|enum|interface)\s+" + re.escape(name) + r"\s*(?::|//|\n)", re.M)
    found = False
    for m in pat.finditer(src):
        start = src.rfind("\n", 0, m.start()) + 1
        i = src.find("{", m.end()-1)
        if i < 0: continue
        depth = 0; j = i
        while j < len(src):
            c = src[j]
            if c == '{': depth += 1
            elif c == '}':
                depth -= 1
                if depth == 0: break
            j += 1
        out.append(f"\n===== {name} =====\n" + src[start:j+1])
        found = True
    if not found:
        out.append(f"\n===== {name}: NOT FOUND =====\n")
pathlib.Path(r"H:\F261216R3-rework\recon\spec\class_extract2.txt").write_text("\n".join(out), encoding="utf-8")
print("wrote", len(out), "blocks", sum(len(x) for x in out), "chars")
