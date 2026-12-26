#!/usr/bin/env python3
"""Let the scripted player play. usage: play.py name [key=value ...]
keys: mod=<folder or zip, or none for plain Space Age>  seed=12345  hours=20  spm=60  think=60  radius=26  biters=false  goals=a,b,c"""
import json, os, re, shutil, subprocess, sys
FAC = os.environ.get("FACTORIO", "/tmp/w/fac/opt/factorio")
OUT = os.environ.get("OUT", "/tmp/w/play")
HERE = os.path.dirname(os.path.abspath(__file__))
name, opt = sys.argv[1], dict(a.split("=", 1) for a in sys.argv[2:])
mod = opt.get("mod", os.path.join(HERE, "..", "..", "refractorio"))
goals = opt.get("goals", "automation,electric-mining-drill,logistic-science-pack,advanced-material-processing,ds-ore-crushing,automation-2,ds-ore-washing,chemical-science-pack,rocket-silo").split(",")
d = f"{OUT}/{name}"
shutil.rmtree(d, ignore_errors=True); os.makedirs(d + "/mods"); os.makedirs(d + "/wd")
names = ["base", "elevated-rails", "quality", "recycler", "space-age"]
if mod != "none":
    mod = os.path.abspath(mod); names.append("refractorio")
    os.symlink(mod, d + "/mods/" + (os.path.basename(mod) if mod.endswith(".zip") else "refractorio"))
shutil.copytree(HERE + "/bot", d + "/mods/refractorio-playthrough"); names.append("refractorio-playthrough")
hours = float(opt.get("hours", 20)); ticks = int(hours * 216000)
lua = "{" + ",".join(f'"{g}"' for g in goals) + "}"
open(d + "/mods/refractorio-playthrough/config.lua", "w").write(f'return {{spm = {opt.get("spm", 60)}, think = {opt.get("think", 60)}, radius = {opt.get("radius", 26)}, limit = {ticks - 100}, verbose = true, biters = {opt.get("biters", "false")}, goals = {lua}}}\n')
json.dump({"mods": [{"name": n, "enabled": True} for n in names]}, open(d + "/mods/mod-list.json", "w"))
open(d + "/c.ini", "w").write(f"[path]\nread-data={FAC}/data\nwrite-data={d}/wd\n")
base = [FAC + "/bin/x64/factorio", "-c", d + "/c.ini", "--mod-directory", d + "/mods"]
subprocess.run(base + ["--create", d + "/t.zip", "--map-gen-seed", opt.get("seed", "12345")], stdout=open(d + "/create.txt", "w"), stderr=subprocess.STDOUT)
# One core: the engine spends most of a small game waking its worker threads, so this is over twice as fast.
p = subprocess.Popen(["taskset", "-c", opt.get("cpu", str(os.getpid() % os.cpu_count()))] + base + ["--benchmark", d + "/t.zip", "--benchmark-ticks", str(ticks)], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
with open(d + "/log.txt", "w") as f:
    for line in p.stdout:
        f.write(line); f.flush()
        if "PT DONE" in line: p.terminate(); break
p.wait()
for line in open(d + "/log.txt"):
    if re.search(r"PT \d.*(DONE|STUCK|END|waits|spent|map|overflow|surplus)", line): print(re.sub(r"^.*?PT ", "", line.rstrip())[:700])
    elif re.search(r"rror|traceback|__refractorio", line) and "Checksum" not in line: print(line.rstrip()[:400])
