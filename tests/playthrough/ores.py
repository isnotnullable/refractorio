#!/usr/bin/env python3
"""How far away and how rich the nearest ores are, over many maps. usage: ores.py <mod folder or none> seed [seed ...]"""
import json, os, shutil, subprocess, sys
FAC = os.environ.get("FACTORIO", "/tmp/w/fac/opt/factorio"); OUT = os.environ.get("OUT", "/tmp/w/ores")
LUA = '''script.on_init(function()
  local s = game.surfaces.nauvis s.request_to_generate_chunks({0, 0}, 22) s.force_generate_chunk_requests()
  local out = {}
  for _, e in pairs(s.find_entities_filtered{type = "resource"}) do
    local d = math.sqrt(e.position.x ^ 2 + e.position.y ^ 2)
    local r = out[e.name] or {near = d, a200 = 0, a400 = 0, a700 = 0} out[e.name] = r
    r.near = math.min(r.near, d)
    if d < 200 then r.a200 = r.a200 + e.amount end if d < 400 then r.a400 = r.a400 + e.amount end if d < 700 then r.a700 = r.a700 + e.amount end
  end
  log("ORES " .. helpers.table_to_json(out))
end)'''
mod, seeds = sys.argv[1], sys.argv[2:]
rows = {}
for seed in seeds:
    d = f"{OUT}/{os.path.basename(mod)}-{seed}"; shutil.rmtree(d, ignore_errors=True); os.makedirs(d + "/mods/survey")
    names = ["base", "elevated-rails", "quality", "recycler", "space-age", "survey"]
    if mod != "none": os.symlink(os.path.abspath(mod), d + "/mods/refractorio"); names.append("refractorio")
    json.dump({"name": "survey", "version": "1.0.0", "title": "s", "author": "M", "factorio_version": "2.1"}, open(d + "/mods/survey/info.json", "w"))
    open(d + "/mods/survey/control.lua", "w").write(LUA)
    json.dump({"mods": [{"name": n, "enabled": True} for n in names]}, open(d + "/mods/mod-list.json", "w"))
    open(d + "/c.ini", "w").write(f"[path]\nread-data={FAC}/data\nwrite-data={d}\n")
    r = subprocess.run(["taskset", "-c", str(os.getpid() % os.cpu_count()), FAC + "/bin/x64/factorio", "-c", d + "/c.ini", "--mod-directory", d + "/mods", "--create", d + "/t.zip", "--map-gen-seed", seed], capture_output=True, text=True)
    for l in r.stdout.splitlines():
        if "ORES {" in l:
            for k, v in json.loads(l[l.index("{", l.index("ORES")):]).items(): rows.setdefault(k, []).append(v)
    shutil.rmtree(d)
n = len(seeds)
print(f"{n} maps, nearest tile and ore within 200 / 400 / 700 tiles")
for k, v in sorted(rows.items()):
    near = sorted(x["near"] for x in v) + [9999] * (n - len(v))
    med = lambda key: sorted([x[key] for x in v] + [0] * (n - len(v)))[n // 2] / 1000
    low = lambda key: sorted([x[key] for x in v] + [0] * (n - len(v)))[0] / 1000
    print(f"{k:18} nearest median {near[n//2]:5.0f}  worst {near[-1]:5.0f} | k ore median {med('a200'):7.0f} {med('a400'):7.0f} {med('a700'):7.0f} | least {low('a200'):7.0f} {low('a400'):7.0f} {low('a700'):7.0f} | none within 700: {sum(x['a700'] == 0 for x in v) + n - len(v)}")
