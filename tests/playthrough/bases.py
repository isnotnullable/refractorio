#!/usr/bin/env python3
"""Work out a base for a planet's science pack and run it in the game engine.

usage: bases.py mod-dump.json [planet ...] [minutes=40] [rate=30]     (vanilla: MODDED=0 and a vanilla dump)
"""
import collections, json, math, os, shutil, subprocess, sys
import economy, tree
FAC = os.environ.get("FACTORIO", "/tmp/w/fac/opt/factorio"); OUT = os.environ.get("OUT", "/tmp/w/base"); HERE = os.path.dirname(os.path.abspath(__file__))
MODDED = os.environ.get("MODDED", "1") == "1"
PACKS = {"vulcanus": "metallurgic-science-pack", "fulgora": "electromagnetic-science-pack", "gleba": "agricultural-science-pack", "aquilo": "cryogenic-science-pack"}
def lua(x):
    if isinstance(x, dict): return "{" + ", ".join(f"[{json.dumps(k)}] = {lua(v)}" for k, v in x.items()) + "}"
    if isinstance(x, (list, tuple)): return "{" + ", ".join(map(lua, x)) + "}"
    return json.dumps(x)
def plan(eco, planet, rate):
    item = PACKS[planet]; tech = item
    techs = eco.before(tech, (item,))
    known = eco.w.closure(techs)[0]
    res, cols, _, _ = eco.solve(item, rate / 60, techs, sorted(known))
    machines, supply, convert = {}, collections.Counter(), []
    for c, v in zip(cols, res.x):
        if v < 1e-7: continue
        if c[0] == "make" and c[2] == planet:
            if c[3] == "by hand": supply[c[1]] += 0; continue
            tier = eco.w.machine_tier.get(c[3], 1)
            # Of the poles the player has, a small one that stands beside one machine will do.
            poles = [p for p, t in eco.w.poles.items() if p in known and t >= tier] if eco.modded else ["substation"]
            pole = min(poles, key=lambda p: (eco.w.poles.get(p, 1), -eco.data["electric-pole"][p]["supply_area_distance"]))
            machines[c[1]] = (c[1], c[3], math.ceil(v * c[4] * 1.15), pole, v)
        elif c[0] == "raw" and c[2] == planet: supply[c[1]] += v * 60 * 1.15
        elif c[0] == "ship" and c[3] == planet: supply[c[1]] += v * 60 * 1.15
        elif c[0] == "wait" and c[2] == planet:
            i = eco.w.items[c[1]]; convert.append((c[1], i["spoil_result"], v * 60 * 1.2))
    # How much of each thing the plan makes in five minutes: that is brought along.
    flow = collections.Counter()
    for c, v in zip(cols, res.x):
        if c[0] == "make" and c[2] == planet and v > 1e-7:
            for x in eco.data["recipe"][c[1]].get("results") or []: flow[x["name"]] += v * 300 * economy.amount(x)
    flow = {k: math.ceil(v) for k, v in flow.items()}
    first = {k: v for k, v in flow.items() if k != item}
    return item, sorted(techs), list(machines.values()), dict(supply), convert, first
if __name__ == "__main__":
    eco = economy.Economy(json.load(open(sys.argv[1])), MODDED)
    o = dict(a.split("=", 1) for a in sys.argv[2:] if "=" in a); rate = float(o.get("rate", 30)); minutes = int(o.get("minutes", 40))
    for planet in [a for a in sys.argv[2:] if "=" not in a] or list(PACKS):
        item, techs, lines, supply, convert, first = plan(eco, planet, rate)
        d = f"{OUT}/{planet}-{'mod' if MODDED else 'van'}"; shutil.rmtree(d, ignore_errors=True); os.makedirs(d + "/mods"); os.makedirs(d + "/wd")
        names = ["base", "elevated-rails", "quality", "recycler", "space-age"]
        if MODDED: os.symlink(os.path.abspath(tree.MOD), d + "/mods/refractorio"); names.append("refractorio")
        shutil.copytree(HERE + "/base", d + "/mods/refractorio-base"); names.append("refractorio-base")
        open(d + "/mods/refractorio-base/config.lua", "w").write("return " + lua({"planet": planet, "item": item, "rate": rate, "minutes": minutes, "techs": techs, "lines": lines, "supply": supply, "convert": convert, "first": first}) + "\n")
        json.dump({"mods": [{"name": n, "enabled": True} for n in names]}, open(d + "/mods/mod-list.json", "w"))
        open(d + "/c.ini", "w").write(f"[path]\nread-data={FAC}/data\nwrite-data={d}/wd\n")
        base = [FAC + "/bin/x64/factorio", "-c", d + "/c.ini", "--mod-directory", d + "/mods"]
        log = "".join(subprocess.run(base + a, capture_output=True, text=True).stdout for a in (["--create", d + "/t.zip", "--map-gen-seed", "1"], ["--benchmark", d + "/t.zip", "--benchmark-ticks", str(minutes * 3600 + 5)]))
        open(d + "/log.txt", "w").write(log)
        print(f"== {planet}, {'mod' if MODDED else 'vanilla'}: {sum(l[2] for l in lines)} machines in {len(lines)} lines; from the ground or shipped in, a minute:", ", ".join(f"{k} {v:.1f}" for k, v in sorted(supply.items(), key=lambda x: -x[1]) if v >= 0.05))
        for l in log.splitlines():
            if "BASE " in l: print("  ", l[l.index("BASE ") + 5:])
            elif "rror" in l and "BASE" not in l: print("  ", l[:300])
