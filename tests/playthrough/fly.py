#!/usr/bin/env python3
"""Fly a real ship to a planet and back. usage: fly.py name [mod=none] [to=vulcanus] [hours=2] [radiators=0] [radiator=ds-radiator] [engines=4] [damage=2] [cpu=0]"""
import json, os, shutil, subprocess, sys
FAC = os.environ.get("FACTORIO", "/tmp/w/fac/opt/factorio"); OUT = os.environ.get("OUT", "/tmp/w/fly"); HERE = os.path.dirname(os.path.abspath(__file__))
name, o = sys.argv[1], dict(a.split("=", 1) for a in sys.argv[2:])
mod = o.get("mod", os.path.join(HERE, "..", "..", "refractorio")); to = o.get("to", "vulcanus")
d = f"{OUT}/{name}"; shutil.rmtree(d, ignore_errors=True); os.makedirs(d + "/mods"); os.makedirs(d + "/wd")
names = ["base", "elevated-rails", "quality", "recycler", "space-age"]
if mod != "none": mod = os.path.abspath(mod); os.symlink(mod, d + "/mods/" + (os.path.basename(mod) if mod.endswith(".zip") else "refractorio")); names.append("refractorio")
shutil.copytree(HERE + "/ship", d + "/mods/refractorio-ship"); names.append("refractorio-ship")
hours = float(o.get("hours", 2))
techs = o.get("techs", f"planet-discovery-{to}").split(",")
open(d + "/mods/refractorio-ship/config.lua", "w").write("return {to = %s, radiators = %s, radiator = %s, engines = %s, damage = %s, hours = %s, every = %s, techs = {%s}}\n" % (json.dumps(to), o.get("radiators", 0), json.dumps(o.get("radiator", "ds-radiator")), o.get("engines", 4), o.get("damage", 2), hours, o.get("every", 18000), ",".join(map(json.dumps, techs))))
json.dump({"mods": [{"name": n, "enabled": True} for n in names]}, open(d + "/mods/mod-list.json", "w"))
open(d + "/c.ini", "w").write(f"[path]\nread-data={FAC}/data\nwrite-data={d}/wd\n")
base = ["taskset", "-c", o.get("cpu", "0"), FAC + "/bin/x64/factorio", "-c", d + "/c.ini", "--mod-directory", d + "/mods"]
log = subprocess.run(base + ["--create", d + "/t.zip", "--map-gen-seed", "1"], capture_output=True, text=True).stdout
log += subprocess.run(base + ["--benchmark", d + "/t.zip", "--benchmark-ticks", str(int(hours * 216000))], capture_output=True, text=True).stdout
open(d + "/log.txt", "w").write(log)
for l in log.splitlines():
    if "SHIP " in l: print(l[l.index("SHIP ") + 5:][:600])
    elif "rror" in l or "__refractorio" in l and "Checksum" not in l: print(l[:300])
