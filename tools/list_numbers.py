#!/usr/bin/env python3
"""List every recipe, technology and building that differs between two prototype dumps, with its numbers.

usage: list_numbers.py old.json new.json docs/numbers-0.2.md
A dump is what `factorio --dump-data` writes. Dump, vent, barrel and recycling recipes are counted, not listed.
"""
import json, sys
old, new = (json.load(open(p)) for p in sys.argv[1:3])
lines = ["# Numbers of Refractorio 0.2", "", "Written by `tools/list_numbers.py` from the game's own data, compared with 0.1.1. The choices behind these numbers are in `decisions-0.2.md`.", ""]
def part(x):
    amount = x.get("amount", x.get("amount_min"))
    if "amount_max" in x and x["amount_max"] != amount: amount = f"{amount} to {x['amount_max']}"
    chance = x.get("independent_probability")
    if "shared_probability" in x: chance = round(x["shared_probability"]["max"] - x["shared_probability"]["min"], 4)
    return f"{amount} {x['name']}" + (f" ({chance * 100:g}%)" if chance not in (None, 1) else "")
def parts(l): return ", ".join(map(part, l)) if isinstance(l, list) and l else "nothing"
def where(r):
    c = r.get("surface_conditions") or []
    return "; ".join(f"{x['property']} {x.get('min', '')}{' to ' if 'min' in x and 'max' in x and x['min'] != x['max'] else '' if x.get('min') == x.get('max') else ' to '}{x.get('max', '') if x.get('min') != x.get('max') else ''}".strip() for x in c)
def row(*cells): lines.append("| " + " | ".join(str(c).replace("|", "/") for c in cells) + " |")
def table(head): row(*head); row(*["---"] * len(head))
def recipe(r): return (", ".join(r.get("categories") or ["crafting"]), f"{r.get('energy_required', 0.5):g}", parts(r.get("ingredients")), parts(r.get("results")), where(r))
quiet = lambda n: n.startswith(("ds-dump-", "ds-vent-")) or n.endswith(("-recycling", "-barrel")) and n != "scrap-recycling"
R, Q = new["recipe"], old["recipe"]
fresh = sorted(n for n in R if n not in Q and not R[n].get("hidden"))
lines += ["## New recipes", "", f"{sum(not quiet(n) for n in fresh)} recipes, and {sum(quiet(n) for n in fresh)} for dumping, venting, barrels and recycling.", ""]
table(["Recipe", "Made in", "Seconds", "Takes", "Gives", "Only where"])
for n in fresh:
    if not quiet(n): row(n, *recipe(R[n]))
changed = sorted(n for n in R if n in Q and not quiet(n) and recipe(R[n]) != recipe(Q[n]))
lines += ["", "## Changed recipes", ""]
table(["Recipe", "", "Made in", "Seconds", "Takes", "Gives", "Only where"])
for n in changed: row(n, "0.1.1", *recipe(Q[n])); row("", "0.2", *recipe(R[n]))
gone = sorted(n for n in Q if n not in R)
if gone: lines += ["", "Removed: " + ", ".join(gone) + "."]
def tech(t):
    u = t.get("unit") or {}
    packs = ", ".join(i[0].replace("-science-pack", "") for i in u.get("ingredients") or [])
    t_ = t.get("research_trigger")
    cost = f"{u.get('count') or u.get('count_formula')} x {u.get('time')} s" if u else f"{t_['type']} {t_.get('item') or t_.get('entity') or t_.get('fluid') or ''}" if t_ else ""
    opens = ", ".join(e.get("recipe") or e["type"] for e in t.get("effects") or [] if not e.get("hidden"))
    return cost, packs, ", ".join(sorted(t.get("prerequisites") or [])), opens
T, S = new["technology"], old["technology"]
lines += ["", "## New technologies", ""]
table(["Technology", "Cost", "Packs", "After", "Opens"])
for n in sorted(T):
    if n not in S and not T[n].get("hidden"): row(n, *tech(T[n]))
lines += ["", "## Changed technologies", ""]
table(["Technology", "What", "Before", "Now"])
for n in sorted(T):
    if n in S:
        for label, a, b in zip(("cost", "packs", "after", "opens"), tech(S[n]), tech(T[n])):
            if a != b: row(n, label, a or "nothing", b or "nothing")
KEYS = ("max_health", "crafting_speed", "energy_usage", "module_slots", "mining_speed", "resource_searching_radius", "inventory_size", "maximum_wire_distance", "supply_area_distance", "production", "performance_at_night",
        "consumption", "neighbour_bonus", "speed", "max_payload_size", "energy_per_move", "max_energy", "researching_speed", "rotation_speed", "extension_speed", "stack_size_bonus", "max_distance_of_sector_revealed",
        "max_distance_of_nearby_sector_revealed", "energy_per_sector", "max_power_output", "distribution_effectivity", "min_performance", "max_performance", "effectivity", "attack_parameters", "energy_source", "heat_buffer", "heating_energy", "surface_conditions")
def slim(k, v):
    if k == "attack_parameters": return {x: v[x] for x in ("range", "cooldown", "damage_modifier") if x in v} | ({"energy": v["ammo_type"].get("energy_consumption")} if isinstance(v.get("ammo_type"), dict) else {})
    if k == "energy_source": return {x: v[x] for x in ("buffer_capacity", "input_flow_limit", "output_flow_limit", "drain", "fuel_categories", "effectivity", "emissions_per_minute") if x in v}
    if k == "heat_buffer": return {x: v[x] for x in ("max_temperature", "specific_heat", "max_transfer", "min_working_temperature") if x in v}
    return v
def stats(e): return {k: slim(k, e[k]) for k in KEYS if k in e and slim(k, e[k]) not in ({}, None)}
def text(d): return "; ".join(f"{k} {json.dumps(v) if isinstance(v, (dict, list)) else v}".replace('"', "") for k, v in d.items())
later = lambda x: x.get("hidden")
SKIP = {"recipe", "technology", "item", "fluid", "autoplace-control", "noise-expression", "noise-function", "item-subgroup", "item-group", "recipe-category", "sprite", "tips-and-tricks-item", "optimized-decorative", "tile"}
lines += ["", "## New buildings and other things", ""]
table(["Name", "Kind", "Values"])
for kind in sorted(new):
    if kind in SKIP or not isinstance(new[kind], dict): continue
    for n in sorted(new[kind]):
        if n.startswith("ds-") and n not in old.get(kind, {}) and not later(new[kind][n]): row(n, kind, text(stats(new[kind][n])))
lines += ["", "## Changed buildings and other things", ""]
table(["Name", "Value", "Before", "Now"])
for kind in sorted(new):
    if kind in SKIP or not isinstance(new[kind], dict): continue
    for n in sorted(new[kind]):
        if n in old.get(kind, {}):
            a, b = stats(old[kind][n]), stats(new[kind][n])
            for k in KEYS:
                if a.get(k) != b.get(k): row(n, k, json.dumps(a.get(k)).replace('"', ""), json.dumps(b.get(k)).replace('"', ""))
lines += ["", "## New items and fluids", ""]
table(["Name", "Kind", "Stack", "Decays or spoils", "Fuel"])
for kind in ("item", "fluid", "ammo", "capsule", "tool"):
    for n in sorted(new.get(kind, {})):
        i = new[kind][n]
        if n.startswith("ds-") and n not in old.get(kind, {}) and "barrel" not in n and not later(i):
            row(n, kind, i.get("stack_size", ""), f"{i['spoil_ticks'] / 3600:g} min to {i.get('spoil_result', 'nothing')}" if i.get("spoil_ticks") else "", i.get("fuel_value", "") if i.get("fuel_value") != "0J" else "")
lines += ["", "## Finished but switched off until 0.3", "", "Hidden recipes, technologies and things. What lies beyond the gate is the biggest part of them.", ""]
table(["Recipe", "Made in", "Seconds", "Takes", "Gives", "Only where"])
for n in sorted(R):
    if n.startswith("ds-") and n not in Q and R[n].get("hidden") and not quiet(n): row(n, *recipe(R[n]))
lines.append("")
table(["Technology", "Cost", "Packs", "After", "Opens"])
for n in sorted(T):
    if n not in S and T[n].get("hidden") and T[n].get("enabled") is False: row(n, *tech(T[n]))
lines.append("")
table(["Name", "Kind", "Values"])
for kind in sorted(new):
    if kind in SKIP or not isinstance(new[kind], dict): continue
    for n in sorted(new[kind]):
        if n.startswith("ds-") and n not in old.get(kind, {}) and later(new[kind][n]) and stats(new[kind][n]): row(n, kind, text(stats(new[kind][n])))
open(sys.argv[3], "w").write("\n".join(lines) + "\n")
print(len(fresh), "new and", len(changed), "changed recipes")
