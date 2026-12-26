#!/usr/bin/env python3
"""Walk the whole technology tree on the game's own data and look for places where a player gets stuck.

usage: tree.py mod-dump.json [vanilla-dump.json]     (dumps come from `factorio --dump-data`)

For every technology it asks: with nothing but its own prerequisites researched, can a player make every science
pack it costs? It follows recipes, the machines they need, the planets they run on, voltage, fuel, decay and rockets.
"""
import json, sys
D = json.load(open(sys.argv[1]))
V = json.load(open(sys.argv[2])) if len(sys.argv) > 2 else None

MACHINES = ("assembling-machine", "furnace", "rocket-silo")
# Voltage as in shared.lua. Read from the mod so that it can't drift.
import os, re
MOD = os.environ.get("MOD", os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "refractorio"))
def lua_pairs(path, pattern):
    try: text = open(os.path.join(MOD, path)).read()
    except OSError: return []
    return re.findall(pattern, text)

def tiers():
    level = {"LV": 1, "MV": 2, "HV": 3, "EHV": 4, "UHV": 5, "SC": 6, "NB": 7}
    text = open(os.path.join(MOD, "shared.lua")).read()
    poles = text.split("shared.pole_tiers =")[1].split("}")[0]
    machines = text.split("shared.machine_tiers =")[1].split("}")[0]
    get = lambda t: {a: int(b) for a, b in re.findall(r'\["([\w-]+)"\] = (\d)', t)}
    p, m = get(poles), get(machines)
    for f in sorted(x[:-4] for x in os.listdir(os.path.join(MOD, "shared"))):
        text = open(os.path.join(MOD, "shared", f + ".lua")).read()
        for a, b in re.findall(r'poles\["([\w-]+)"\], poles\["[\w-]+"\] = shared\.(\w+)', text): p[a] = level[b]
        for a, b in re.findall(r'machine(?:s|_tiers)\["([\w-]+)"\] = shared\.(\w+)', text): m[a] = level[b]
    p["ds-extra-high-substation"], p["ds-ultra-high-tower"], p["ds-ultra-high-substation"], p["ds-superconducting-tower"], p["ds-niobium-tower"] = 4, 5, 5, 6, 7
    for name in ("ds-chemical-plant", "ds-electric-mining-drill", "ds-prospector-radar"): m[name + "-2"], m[name + "-3"] = 2, 3
    for name in ("ds-beam-transmitter", "ds-caesium-beam-transmitter"): m[name] = 5
    return p, m

class World:
    def __init__(self, data, modded):
        self.D, self.modded = data, modded
        self.poles, self.machine_tier = tiers() if modded else ({"small-electric-pole": 1}, {})
        R = data["recipe"]
        self.recipes = {n: r for n, r in R.items() if not r.get("parameter") and not n.endswith("-recycling") or n == "scrap-recycling"}
        self.places = {}           # entity -> items that place it
        for kind in data:
            for n, i in data[kind].items():
                if isinstance(i, dict) and i.get("place_result"): self.places.setdefault(i["place_result"], []).append(n)
        self.items = {n: i for kind in data for n, i in data[kind].items() if isinstance(i, dict) and "stack_size" in i}
        self.makers = {}           # category -> entities
        for kind in MACHINES:
            for n, e in data[kind].items():
                for c in e.get("crafting_categories", []): self.makers.setdefault(c, []).append((n, e))
        self.hand = set(data["character"]["character"]["crafting_categories"])
        self.space = {"gravity": 0, "pressure": 0, "magnetic-field": 0}
        self.defaults = {n: p.get("default_value", 0) for n, p in data["surface-property"].items()}
        self.planets = data["planet"]
        self.unlocks = {}
        for t, x in data["technology"].items():
            for e in x.get("effects") or []:
                if e["type"] == "unlock-recipe": self.unlocks.setdefault(t, []).append(e["recipe"])
    def props(self, surface):
        base = dict(self.defaults)
        base.update(self.space if surface == "space" else self.planets[surface].get("surface_properties") or {})
        return base
    def fits(self, thing, surface):
        p = self.props(surface)
        return all(c.get("min", -1e99) <= p.get(c["property"], 0) <= c.get("max", 1e99) for c in thing.get("surface_conditions") or [])
    def ground(self, surface, known):
        """What a player can pick up on a surface without recipes, given the entities that can be built."""
        out = set()
        if surface == "space":
            if "asteroid-collector" in known: out |= {n for n in self.D["asteroid-chunk"] if n in self.items}
            return out
        settings = self.planets[surface].get("map_gen_settings") or {}
        entity = settings.get("autoplace_settings", {}).get("entity", {}).get("settings", {})
        drills = [e for n, e in self.D["mining-drill"].items() if n in known]
        for n in entity:
            r = self.D["resource"].get(n)
            if r:
                m = r["minable"]; cat = r.get("category", "basic-solid")
                able = [d for d in drills if cat in d["resource_categories"]]
                by_hand = cat == "basic-solid" and not m.get("required_fluid")
                if not able and not by_hand: continue
                if m.get("required_fluid") and m["required_fluid"] not in known: continue
                out |= {x["name"] for x in m.get("results") or [{"name": m.get("result")}]}
                continue
            for kind in ("simple-entity", "tree", "plant", "fish"):
                e = self.D.get(kind, {}).get(n)
                if e and e.get("minable"):
                    m = e["minable"]; out |= {x["name"] for x in m.get("results") or ([{"name": m["result"]}] if m.get("result") else [])}
        tiles = settings.get("autoplace_settings", {}).get("tile", {}).get("settings", {})
        if "offshore-pump" in known:
            for t in tiles:
                f = self.D["tile"].get(t, {}).get("fluid")
                if f: out.add(f)
        if surface == "nauvis": out |= {"wood", "raw-fish", "water" if "offshore-pump" in known else "wood"}
        if surface == "gleba" and "agricultural-tower" in known: out |= {"yumako", "jellynut"}
        if surface == "gleba": out |= {"pentapod-egg", "spoilage", "yumako", "jellynut"}
        if surface == "nauvis" and "capture-robot-rocket" in known: out |= {"biter-egg"}
        return out
    def closure(self, techs, start=()):
        """Items a player can have with these technologies. Everything can be shipped once rockets fly."""
        open_recipes = {n for n, r in self.recipes.items() if r.get("enabled", True)}
        for t in techs: open_recipes |= {r for r in self.unlocks.get(t, []) if r in self.recipes}
        surfaces = ["nauvis"]
        known = set(start)
        while True:
            before = len(known), len(surfaces)
            flying = "rocket-silo" in known and "rocket-part" in known and "space-platform-starter-pack" in known
            if flying:
                if "space" not in surfaces: surfaces.append("space")
                if "thruster" in known and "thruster-fuel" in known and "thruster-oxidizer" in known:
                    for t in techs:
                        for e in self.D["technology"][t].get("effects") or []:
                            if e["type"] == "unlock-space-location" and e["space_location"] in self.planets and e["space_location"] not in surfaces: surfaces.append(e["space_location"])
            tier = max([v for p, v in self.poles.items() if p in known] or [0])
            for s in surfaces:
                known |= self.ground(s, known)
                if s == "nauvis" and "boiler" in known: known.add("steam")
                if "heat-exchanger" in known: known.add("steam")
                if s == "vulcanus" and "pumpjack" in known: known.add("sulfuric-acid")
                for n in open_recipes:
                    r = self.recipes[n]
                    if not self.fits(r, s): continue
                    if not all(i["name"] in known for i in r.get("ingredients") or []): continue
                    cats = r.get("categories") or [r.get("category", "crafting")]
                    fluid = any(x.get("type") == "fluid" for x in (r.get("ingredients") or []) + (r.get("results") or []))
                    able = any(c in self.hand for c in cats) and not fluid
                    if not able:
                        for c in cats:
                            for m, e in self.makers.get(c, []):
                                if m != "character" and not (m in known): continue
                                if not self.fits(e, s): continue
                                electric = e.get("energy_source", {}).get("type") == "electric"
                                if electric and self.modded and self.machine_tier.get(m, 1) > tier: continue
                                if electric and tier == 0: continue
                                able = True
                    if able: known |= {x["name"] for x in r.get("results") or []}
            for n in list(known):
                i = self.items.get(n)
                if not i: continue
                if i.get("spoil_result"): known.add(i["spoil_result"])
                if i.get("place_result"): known.add(i["place_result"])
                if i.get("burnt_result") : known.add(i["burnt_result"])
            if (len(known), len(surfaces)) == before: return known, surfaces, open_recipes

def ancestors(D, t, memo):
    if t in memo: return memo[t]
    memo[t] = set(); out = set()
    for p in D["technology"][t].get("prerequisites") or []: out |= {p} | ancestors(D, p, memo)
    memo[t] = out
    return out

def check(data, modded):
    w, memo, bad = World(data, modded), {}, {}
    for t, x in data["technology"].items():
        if x.get("hidden") or x.get("enabled") is False and t != "ds-copper-refining": continue
        have, surfaces, _ = w.closure(ancestors(data, t, memo))
        if x.get("unit"):
            missing = [i[0] for i in x["unit"]["ingredients"] if i[0] not in have]
            if missing: bad[t] = ("packs", missing)
        else:
            g = x["research_trigger"]; item = g.get("item"); item = item["name"] if isinstance(item, dict) else item
            if g["type"] == "craft-item" and item not in have: bad[t] = ("trigger", [item])
        own, _, _ = w.closure(ancestors(data, t, memo) | {t})
        for r in w.unlocks.get(t, []):
            if r.endswith("-recycling") or "barrel" in r or r.startswith(("ds-dump-", "ds-vent-")): continue
            q = data["recipe"][r]
            for i in q.get("ingredients") or []:
                if i["name"] not in own: bad.setdefault(t + " > " + r, ("recipe can't be made yet", []))[1].append(i["name"])
    return w, bad

if __name__ == "__main__":
    w, bad = check(D, True)
    old = check(V, False)[1] if V else {}
    print("== only in the mod"); [print("  ", k, *v) for k, v in bad.items() if k not in old]
    print("== in plain Space Age too"); [print("  ", k, *v) for k, v in bad.items() if k in old]
    everything = {t for t, x in D["technology"].items() if not x.get("hidden")}
    have, surfaces, open_recipes = w.closure(everything)
    print("== surfaces reached", surfaces)
    print("== open recipes whose ingredients never appear")
    for r in sorted(open_recipes):
        lost = [i["name"] for i in D["recipe"][r].get("ingredients") or [] if i["name"] not in have]
        if lost and not D["recipe"][r].get("hidden"): print("  ", r, lost)
