import re,pathlib,sys
s=pathlib.Path(r"H:\F261216R3-rework\recon\decompiled\il2cppdumper\dump.cs").read_text(encoding="utf-8",errors="replace")
names=sys.argv[1:]
out=[]
for n in names:
    m=re.search(r"^(?:public |internal |private )?(?:sealed |abstract |static )*(?:class|struct|enum|interface)\s+"+re.escape(n)+r"\b[^\n]*\n?\{",s,re.M)
    if not m: out.append(f"== {n} NOT FOUND =="); continue
    i=s.find("{",m.start());d=0;j=i
    while j<len(s):
        if s[j]=="{": d+=1
        elif s[j]=="}":
            d-=1
            if d==0:break
        j+=1
    out.append("== "+n+" ==\n"+s[m.start():j+1])
pathlib.Path(r"H:\F261216R3-rework\recon\spec\enum_extract.txt").write_text("\n".join(out),encoding="utf-8")
print("done",len(out))
