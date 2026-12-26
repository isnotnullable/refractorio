#!/usr/bin/env python3
"""What a steady 60 science packs a minute costs, with this mod and without, on every planet it needs.

usage: economy.py mod-dump.json vanilla-dump.json [item ...]    (dumps come from `factorio --dump-data`)

For each item it solves a linear program over all recipes a player has at that moment, on all surfaces they can reach.
Every product must be used, dumped or shipped away: what can't be made that way is a line that blocks.
No modules, no quality, no decay, machines at the best speed the player has. One rocket carries one ton.
"""
import collections, json, sys
import numpy as np
from scipy.optimize import linprog
from scipy.sparse import coo_matrix
sys.argv, args = sys.argv[:1] + sys.argv[1:2], sys.argv[1:]
import tree

ORE = 1.0 # one ore or chunk from the ground
MACHINE_SECOND = 0.05 # one second of one machine counts as so much raw material
ROCKET = 1500 # one rocket load counts as so much raw material

def amount(x):
    if "amount" in x: a = x["amount"]
    else: a = (x.get("amount_min", 0) + x.get("amount_max", 0)) / 2
    p = x.get("independent_probability", x.get("probability", 1))
    s = x.get("shared_probability")
    if s: p = p * (s["max"] - s["min"])
    return a * p + x.get("extra_count_fraction", 0)

class Economy:
    def __init__(self, data, modded):
        self.data, self.modded, self.w, self.memo = data, modded, tree.World(data, modded), {}
    def solve(self, item, per_second, techs, keep=(), only=None):
        w = self.w
        known, surfaces, recipes = w.closure(techs)
        if only: surfaces = [only] # nothing comes from elsewhere but machines
        tier = max([v for p, v in w.poles.items() if p in known] or [0])
        fluids = set(self.data["fluid"])
        cols, cost, rows = [], [], collections.defaultdict(dict)
        def add(name, c, change):
            k = len(cols); cols.append(name); cost.append(c)
            for key, v in change.items():
                if v: rows[key][k] = rows[key].get(k, 0) + v
        for s in surfaces:
            for n in self.lasting(s, known): add(("raw", n, s), 0.02 if n in ("water", "lava", "heavy-oil", "ammoniacal-solution") else 0.1 if n in fluids else ORE, {(n, s): 1})
            if s == "vulcanus" and "pumpjack" in known: add(("raw", "sulfuric-acid", s), 0.1, {("sulfuric-acid", s): 1})
            if "steam" in known: add(("raw", "steam", s), 0.1, {("steam", s): 1, ("water", s): -0.1})
            for n, i in w.items.items(): # what goes off, or gets sorted out by waiting
                if i.get("spoil_result") and n in known: add(("wait", n, s), 0.01, {(n, s): -1, (i["spoil_result"], s): 1})
            more = [n for n in self.data["recipe"] if n.endswith("-recycling") and n not in w.recipes] if "recycler" in known else []
            for n in list(recipes) + more:
                r = self.data["recipe"][n]
                if r.get("hidden") and "dump" not in n and "vent" not in n and n not in more: continue
                if not w.fits(r, s): continue
                if not all(i["name"] in known for i in r.get("ingredients") or []): continue
                best = None
                cats = r.get("categories") or [r.get("category", "crafting")]
                for c in cats:
                    if c in w.hand and best is None and not any(x.get("type") == "fluid" for x in (r.get("ingredients") or []) + (r.get("results") or [])): best = ((-1, 0), "by hand", {})
                    for m, e in w.makers.get(c, []):
                        if m == "character" or m not in known or not w.fits(e, s): continue
                        electric = e.get("energy_source", {}).get("type") == "electric"
                        if electric and self.modded and w.machine_tier.get(m, 1) > tier: continue
                        prod = ((e.get("effect_receiver") or {}).get("base_effect") or {}).get("productivity", 0)
                        if not r.get("allow_productivity"): prod = 0
                        rank = (prod, e.get("crafting_speed", 1))
                        if best is None or rank > best[0]: best = (rank, m, e)
                if not best: continue
                (prod, speed), m, e = best
                if m == "by hand": prod, speed = 0, 1
                change = collections.defaultdict(float)
                for i in r.get("ingredients") or []: change[(i["name"], s)] -= i["amount"]
                for x in r.get("results") or []:
                    a, free = amount(x), x.get("ignored_by_productivity", 0) or 0
                    change[(x["name"], s)] += a + prod * max(0, a - free * min(1, a))
                t = r.get("energy_required", 0.5) / speed
                add(("make", n, s, m, t), MACHINE_SECOND * t, change)
        orbit = [s for s in surfaces]
        for s in surfaces:
            for n in known:
                if n in w.items and len(surfaces) > 1:
                    weight = w.items[n].get("weight") or 1000 # grams; estimated by the game when not given
                    stack = w.items[n].get("stack_size", 1)
                    load = 1e6 / weight if w.items[n].get("weight") else stack * 5
                    for q in surfaces:
                        if q != s: add(("ship", n, s, q, load), (ROCKET / load if s != "space" else 0) + 0.2, {(n, s): -1, (n, q): 1})
        for s in surfaces: add(("done", item, s), 0, {(item, s): -1, ("goal", ""): 1})
        for n in keep: # what may be piled up
            for s in surfaces: add(("pile", n, s), 50, {(n, s): -1})
        keys = {k: i for i, k in enumerate(rows)}
        A = coo_matrix(([v for k in rows for v in rows[k].values()], ([keys[k] for k in rows for _ in rows[k]], [c for k in rows for c in rows[k]])), shape=(len(keys), len(cols))).tocsr()
        b = np.zeros(len(keys)); b[keys[("goal", "")]] = per_second
        res = linprog(cost, A_eq=A, b_eq=b, bounds=(0, None), method="highs")
        return res, cols, surfaces, known
    def lasting(self, surface, known):
        """Everything from the ground that doesn't run out after a few rocks."""
        found = self.w.ground(surface, known)
        if surface == "space": return found
        planet = (self.data["planet"][surface].get("map_gen_settings") or {}).get("autoplace_settings", {}).get("entity", {}).get("settings", {})
        ores = set()
        for n in planet:
            m = self.data["resource"].get(n, {}).get("minable")
            if m: ores |= {x["name"] for x in m.get("results") or [{"name": m.get("result")}]}
        return {n for n in found if n in ores or n in self.data["fluid"] or n in ("wood", "yumako", "jellynut", "pentapod-egg", "biter-egg")}
    def packs(self, techs): return {i[0] for t in techs for i in (self.data["technology"][t].get("unit") or {}).get("ingredients") or []}
    def before(self, tech, also=()):
        """The technology with all it needs, and everything else that the same science packs pay for."""
        need = tree.ancestors(self.data, tech, self.memo) | {tech}
        have = self.packs(need) | set(also)
        return need | {t for t, x in self.data["technology"].items() if not x.get("hidden") and x.get("enabled") is not False and self.packs(tree.ancestors(self.data, t, self.memo) | {t}) <= have}

def opened_by(data, item):
    """The first technology that opens a recipe for an item."""
    best = None
    for t, x in data["technology"].items():
        if x.get("hidden"): continue
        for e in x.get("effects") or []:
            if e["type"] == "unlock-recipe" and any(r["name"] == item for r in data["recipe"][e["recipe"]].get("results") or []) and not e["recipe"].endswith("-recycling"):
                n = len(tree.ancestors(data, t, {}))
                if best is None or n < best[0]: best = (n, t)
    return best and best[1]

def show(eco, item, techs, only=None):
    res, cols, surfaces, known = eco.solve(item, 1, techs, only=only)
    if res.status != 0:
        every = sorted(known)
        res, cols, surfaces, known = eco.solve(item, 1, techs, every, only)
        if res.status != 0: print(f"   can't be made: {res.message}"); return
        print("   BLOCKS, these pile up:", ", ".join(f"{c[1]}@{c[2]} {60 * v:.1f}/min" for c, v in zip(cols, res.x) if c[0] == "pile" and v > 1e-7))
    raw, machines, power, rockets, dumps = collections.Counter(), collections.Counter(), 0, 0, collections.Counter()
    rare = collections.Counter()
    for c, v in zip(cols, res.x):
        if v < 1e-9: continue
        if c[0] == "raw": raw[c[1]] += v * 60
        elif c[0] == "make":
            machines[c[3]] += v * c[4]
            for kind in tree.MACHINES:
                e = eco.data[kind].get(c[3])
                if e and e.get("energy_source", {}).get("type") == "electric": power += v * c[4] * float(si(e["energy_usage"]))
            if "dump" in c[1] or "vent" in c[1]: dumps[c[1]] += v * 60
            if eco.modded:
                r = eco.data["recipe"][c[1]]
                for x in r.get("results") or []:
                    if x.get("shared_probability") and amount(x) < 0.02: rare[x["name"]] += v * 3600 * amount(x)
        elif c[0] == "ship" and c[2] != "space": rockets += v * 60 / c[4]
    print("   raw a minute:", ", ".join(f"{k} {v:.0f}" for k, v in raw.most_common(14) if v >= 0.5))
    print("   machines:", round(sum(machines.values())), " ", ", ".join(f"{k} {v:.0f}" for k, v in machines.most_common(8) if v >= 0.5))
    print(f"   power {power / 1e6:.0f} MW, rockets a minute {rockets:.2f}")
    if dumps: print("   dumped, recipes a minute:", ", ".join(f"{k} {v:.1f}" for k, v in dumps.most_common(10)))
    if rare: print(f"   rare elements an hour: {sum(rare.values()):.1f} of {len(rare)} kinds; most", ", ".join(f"{k} {v:.2f}" for k, v in rare.most_common(4)))
    return res

def si(t):
    import re
    n, u = re.match(r"([\d.]+)\s*([kMGT]?)", str(t)).groups()
    return float(n) * {"": 1, "k": 1e3, "M": 1e6, "G": 1e9, "T": 1e12}[u]

if __name__ == "__main__":
    mod, van = Economy(json.load(open(args[0])), True), Economy(json.load(open(args[1])), False)
    if args[2:3] == ["stranded"]:
        # What a player who has just landed can make from the ground alone, with machines brought along but no supplies.
        things = ("rocket-part", "transport-belt", "inserter", "assembling-machine-2", "electric-mining-drill", "pipe", "medium-electric-pole", "ds-ehv-pole", "solar-panel", "accumulator", "electronic-circuit", "advanced-circuit", "processing-unit", "low-density-structure", "rocket-fuel", "steel-plate", "concrete", "piercing-rounds-magazine", "thruster-fuel", "thruster-oxidizer", "rocket-silo")
        for planet, pack in (("vulcanus", "metallurgic-science-pack"), ("fulgora", "electromagnetic-science-pack"), ("gleba", "agricultural-science-pack"), ("aquilo", "cryogenic-science-pack")):
            for name, eco in (("mod", mod), ("vanilla", van)):
                techs, no, piles = eco.before(pack, (pack,)), [], []
                for thing in things:
                    if thing not in eco.w.items: continue
                    if eco.solve(thing, 1, techs, only=planet)[0].status == 0: continue
                    known = eco.w.closure(techs)[0]
                    (no if eco.solve(thing, 1, techs, sorted(known), planet)[0].status else piles).append(thing)
                print(f"== {planet}, {name}: can't be made there: {', '.join(no) or 'none'}")
                print(f"   leaves something that piles up: {', '.join(piles) or 'none'}")
        sys.exit()
    items = args[2:] or [n for n in ("logistic-science-pack", "military-science-pack", "chemical-science-pack", "production-science-pack", "utility-science-pack", "space-science-pack", "metallurgic-science-pack", "agricultural-science-pack", "electromagnetic-science-pack", "cryogenic-science-pack", "promethium-science-pack")]
    for item in items:
        for name, eco in (("mod", mod), ("vanilla", van)):
            t = opened_by(eco.data, item)
            if not t: continue
            print(f"== {item} at 60 a minute, {name}, with what the science packs before {t} pay for")
            show(eco, item, eco.before(t))
