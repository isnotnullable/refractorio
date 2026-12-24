-- ticks: 27100
-- beyond
-- Every modifier of a dimension measured against a plain one with the same seed, and what a dimension keeps from Nauvis.
local L = require("lib")
local out, mk = L.out, L.mk
local shared = require("__refractorio__/shared")
local function call(name, ...) return remote.call("refractorio", "gate_" .. name, ...) end
local function land(s, r) s.request_to_generate_chunks({0, 0}, r) s.force_generate_chunk_requests() end
local function ores(s) local r = {} for _, e in pairs(s.find_entities_filtered{type = "resource"}) do if e.name ~= "ds-columbite" then r[e.name] = (r[e.name] or 0) + e.amount end end return r end
local function used(s, pole, name) return pole.electric_network.parent_network.statistics.get_input_count(name) end
local near = {ore = 5, enemies = 11, rest = 3}
local tests =
{
  plain = {}, ["rich-ore"] = {r = 5}, ["poor-ore"] = {r = 5}, ["rich-element"] = {}, ["strong-sun"] = {}, ["weak-sun"] = {}, ["long-days"] = {}, ["long-nights"] = {},
  ["fast-machines"] = {}, ["slow-machines"] = {}, ["thrifty-machines"] = {}, ["hungry-machines"] = {}, productivity = {}, pollution = {}, ["strong-enemies"] = {}
}
script.on_init(function()
  storage.t = {} local t = storage.t
  local n = game.surfaces.nauvis land(n, 5) t.nauvis = ores(n)
  game.forces.player.research_all_technologies()
  game.forces.player.mining_drill_productivity_bonus = 0
  for name, spec in pairs(tests) do
    local names = name == "plain" and {} or {name}
    local s = call("make_surface", "dim-" .. name, names, 4711) land(s, spec.r or (name == "plain" and 5) or 3)
    local q = {s = s, ores = ores(s)}
    q.gate = call("furnish", s, "player", "niobium", names)
    q.element = 0 for _, e in pairs(s.find_entities_filtered{name = "ds-columbite"}) do q.element = q.element + e.amount end
    for _, e in pairs(s.find_entities{{-45, -45}, {-8, -8}}) do e.destroy() end
    -- a solar panel with a load that takes all it gives
    q.sunpole = mk(s, "medium-electric-pole", -40, -40) q.panel = mk(s, "solar-panel", -37.5, -39.5) L.load(s, -42, -42, 1e6)
    -- machines on a source of their own
    q.pole = mk(s, "substation", -20, -20) L.src(s, -24, -20)
    q.gear = mk(s, "assembling-machine-2", -16.5, -20.5) q.gear.set_recipe("iron-gear-wheel") q.gear.insert{name = "iron-plate", count = 400}
    q.belt = mk(s, "assembling-machine-2", -16.5, -24.5) q.belt.set_recipe("inserter") for _, i in pairs{"iron-plate", "iron-gear-wheel", "electronic-circuit"} do q.belt.insert{name = i, count = 200} end
    if name == "productivity" then
      q.barrel = mk(s, "assembling-machine-2", -12.5, -24.5) q.barrel.set_recipe("water-barrel") q.barrels = q.barrel.insert{name = "barrel", count = 100}
    end
    q.lab = mk(s, "lab", -16.5, -16.5)
    for x = -23, -19 do for y = -30, -26 do s.create_entity{name = "stone", position = {x + .5, y + .5}, amount = 100000} end end
    q.drill = mk(s, "electric-mining-drill", -20.5, -27.5) q.chest = mk(s, "steel-chest", -20.5, -29.5)
    t[name] = q
  end
  -- nests lie further out than the start, so these get more land and nothing else
  t.nests = {}
  for _, name in pairs{"plain", "few-enemies", "many-enemies"} do
    local s = call("make_surface", "nests-" .. name, name == "plain" and {} or {name}, 4711) land(s, near.enemies)
    t.nests[name] = s.count_entities_filtered{type = "unit-spawner", force = "enemy"}
    game.delete_surface(s)
  end
end)
local function ratio(name, a, b, want, tolerance, info) out(name, math.abs(a / b - want) <= tolerance, string.format("%.3f, wanted %.3f%s", a / b, want, info and "; " .. info or "")) end
script.on_event(defines.events.on_tick, function(e)
  local t, k = storage.t, e.tick
  if k % 10 == 0 and k < 1860 then t.productivity.barrel.insert_fluid{name = "water", amount = 500} end
  if k == 60 then
    local plain, sum = t.plain, function(list) local n = 0 for _, v in pairs(list) do n = n + v end return n end
    local kinds, missing = 0, {} for _, name in pairs{"ds-magnetite", "ds-chalcopyrite", "coal", "stone"} do if plain.ores[name] then kinds = kinds + 1 else missing[#missing + 1] = name end end
    out("a dimension has Nauvis's minerals", kinds == 4, serpent.line(plain.ores, {comment = false})) out("and another map than Nauvis", sum(plain.ores) ~= sum(t.nauvis), "")
    local solid, land_ = "ds-magnetite", "stone"
    for _, name in pairs{solid, land_, "coal"} do
      ratio("richer ore: " .. name, t["rich-ore"].ores[name], plain.ores[name], 2, 0.03) ratio("poorer ore: " .. name, t["poor-ore"].ores[name], plain.ores[name], 0.5, 0.03) end
    ratio("more of the tuned ore", t["rich-element"].element, plain.element, 2, 0.01, plain.element .. " in a plain one") ratio("richer ore leaves the tuned ore alone", t["rich-ore"].element, plain.element, 1, 0.01)
    L.info("nests within 350 tiles: " .. serpent.line(t.nests, {comment = false}))
    out("fewer and more nests", t.nests["few-enemies"] < 0.6 * t.nests.plain and t.nests["many-enemies"] > 1.8 * t.nests.plain, "")
    local function evolution(q) return game.forces.enemy.get_evolution_factor(q.s) end
    out("enemies are half evolved, or 95%", math.abs(evolution(plain) - 0.5) < 0.01 and math.abs(evolution(t["strong-enemies"]) - 0.95) < 0.01, evolution(plain) .. " and " .. evolution(t["strong-enemies"]))
    out("Nauvis is not touched", game.forces.enemy.get_evolution_factor(game.surfaces.nauvis) < 0.01 and game.surfaces.nauvis.get_property("ds-sky") == 1, "")
    out("no sky, no planet", plain.s.get_property("ds-sky") == 0 and plain.s.planet == nil, "")
    for _, name in pairs{"rocket-silo", "cargo-landing-pad", "ds-relay-ground-station", "ds-relay-receiver", "ds-beam-transmitter", "ds-caesium-beam-transmitter", "ds-niobium-beam-transmitter", "ds-beam-receiver"} do
      if prototypes.entity[name] then out(name .. " does not stand there", not plain.s.can_place_entity{name = name, position = {-30, 20}, force = "player", build_check_type = defines.build_check_type.manual}, "") end end
    remote.call("refractorio", "survey_chunk", plain.s.index, "player", 0, 0)
    for x = -30, 30 do for y = -30, 30 do remote.call("refractorio", "deep_only", plain.s.index, "player", x, y) end end
    out("no deep deposits", #remote.call("refractorio", "deep_list") == 0, "")
  end
  if k == 1860 then
    local p = t.plain
    for _, q in pairs(t) do if type(q) == "table" and q.pole then q.n, q.i = q.gear.products_finished, q.belt.products_finished q.ore = q.chest.get_item_count("stone") q.j = used(q.s, q.pole, "assembling-machine-2") q.dirt = q.s.get_pollution{-20, -20} end end
    ratio("faster machines", t["fast-machines"].n, p.n, 1.25, 0.05) ratio("faster drills", t["fast-machines"].ore, p.ore, 1.25, 0.09) ratio("slower machines", t["slow-machines"].n, p.n, 0.8, 0.05) ratio("slower drills", t["slow-machines"].ore, p.ore, 0.8, 0.09)
    ratio("thrifty machines", t["thrifty-machines"].j, p.j, 0.7, 0.03) ratio("hungry machines", t["hungry-machines"].j, p.j, 1.4, 0.03)
    out("laboratories feel it too", t.productivity.lab.effects.productivity and math.abs(t.productivity.lab.effects.productivity - 0.15) < 0.001, serpent.line(t.productivity.lab.effects))
    local function made(q, name) return (name == "inserter" and q.belt or q.gear).get_output_inventory().get_item_count(name) end
    ratio("extra productivity: gears per plate", made(t.productivity, "iron-gear-wheel") / (400 - t.productivity.gear.get_item_count("iron-plate")), made(p, "iron-gear-wheel") / (400 - p.gear.get_item_count("iron-plate")), 1.15, 0.06)
    ratio("extra productivity on buildings too", made(t.productivity, "inserter"), t.productivity.belt.products_finished, 1, 0.01, made(t.productivity, "inserter") .. " against " .. made(p, "inserter"))
    out("which gives more of them", made(t.productivity, "inserter") > made(p, "inserter") * 1.05, "")
    local r = t.productivity.barrel local empty, full = r.get_item_count("barrel"), r.get_item_count("water-barrel")
    out("but no barrels from nothing", full >= 10 and empty + full <= t.productivity.barrels and empty + full >= t.productivity.barrels - 1, empty .. " empty and " .. full .. " full of " .. t.productivity.barrels)
    ratio("pollution", t.pollution.dirt, p.dirt, 2, 0.1)
  end
  if k == 1800 then for _, q in pairs(t) do if type(q) == "table" and q.sunpole then q.sun = q.sunpole.electric_network.parent_network.statistics.get_output_count("solar-panel") end end end
  if k == 1800 + 25200 then
    local function day(q) return q.sunpole.electric_network.parent_network.statistics.get_output_count("solar-panel") - q.sun end
    local p = day(t.plain) L.info(string.format("a solar panel gives %.1f kW on average over a plain day", p / 420 / 1000))
    ratio("stronger sunlight", day(t["strong-sun"]), p, 2, 0.02) ratio("weaker sunlight", day(t["weak-sun"]), p, 0.5, 0.02)
    ratio("longer days", day(t["long-days"]), p, 0.87 / 0.7, 0.03) ratio("longer nights", day(t["long-nights"]), p, 0.3 / 0.7, 0.03)
    L.done()
  end
end)
