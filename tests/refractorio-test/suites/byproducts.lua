-- ticks: 9100
-- One measurement for each byproduct that makes a building, an item or a script of its own. Ion thrusters are in byproducts-flight.
local L = require("lib")
local out, mk, src = L.out, L.mk, L.src
local function near(a, b, share) return a and math.abs(a - b) <= math.abs(b) * share end
local function use(name, user, x, y)
  local chest = user.surface.create_entity{name = "steel-chest", position = {x + 0.5, y + 30.5}, force = "player"}
  chest.insert{name = name, count = 1}
  chest.get_inventory(1)[1].use_capsule(user, {x, y})
  chest.destroy()
end
local function target(s, x, y) local b = mk(s, "behemoth-biter", x, y, {force = "enemy"}) b.disabled_by_script = true return b end

script.on_init(function()
  storage.t = {} local t = storage.t
  game.map_settings.enemy_evolution.enabled = false
  local s = L.lab(1000) t.s = s
  s.request_to_generate_chunks({0, 0}, 12) s.force_generate_chunk_requests()

  -- Wall: the same blows on both
  local function blows(name, x) local w, n = mk(s, name, x, -150), 0 while w.valid and n < 1000 do w.damage(90, "enemy", "physical") n = n + 1 end return n end
  local stone, boron = blows("stone-wall", 0.5), blows("ds-boron-carbide-wall", 3.5)
  out("a boron carbide wall takes more than twice the blows", boron >= stone * 2, string.format("%d against %d blows of a big biter", boron, stone))
  local wall = mk(s, "stone-wall", 8.5, -150)
  out("it replaces a stone wall in place", s.can_fast_replace{name = "ds-boron-carbide-wall", position = wall.position, force = "player"}, "")

  -- Medical kit, with and without armour
  for index, armour in pairs{false, "modular-armor"} do
    local man = mk(s, "character", 20 + index * 3, -150)
    if armour then man.get_inventory(defines.inventory.character_armor).insert{name = armour, count = 1} end
    man.health = 5 use("raw-fish", man, 20 + index * 3, -150) local fish = man.health - 5
    man.health = 5 local before = man.health use("ds-medical-kit", man, 20 + index * 3, -150)
    out("a medical kit heals 250" .. (armour and " in armour" or ""), man.health >= 250, string.format("%.0f to %.0f, a fish gives %.0f", before, man.health, fish))
    man.destroy()
  end

  -- Poison: a biter in each cloud
  t.poison = {}
  for index, name in pairs{"poison-capsule", "ds-bromine-capsule"} do
    local x = -200 + index * 100
    local man = mk(s, "character", x, -200) man.destructible = false
    use(name, man, x, -200 + 15) t.poison[index] = {t = target(s, x, -200 + 15), n = 0, lost = 0}
  end

  -- Gun turret: enemies at 24 and 28 tiles
  t.range = {}
  for index, name in pairs{"gun-turret", "ds-infrared-turret"} do
    for step, distance in pairs{16, 24, 28} do
      local x, y = -300 + index * 70, 60 + step * 45
      local g = mk(s, name, x, y) g.insert{name = "firearm-magazine", count = 10}
      t.range[index * 10 + step] = {t = target(s, x + distance, y), g = g}
    end
  end
  -- Bullets
  t.shots = {}
  for index, name in pairs{"piercing-rounds-magazine", "uranium-rounds-magazine", "ds-osmium-rounds-magazine"} do
    local x, y = 100, 60 + index * 45
    local g = mk(s, "gun-turret", x, y) g.insert{name = name, count = 10}
    t.shots[index] = {t = target(s, x + 8, y), name = name, n = 0, lost = 0}
  end

  -- Stack inserter, chest to chest
  src(s, 0, 0) mk(s, "substation", 3, 0) t.move = {}
  for index, name in pairs{"stack-inserter", "ds-terbium-stack-inserter"} do
    local x = 8.5 + index * 4 mk(s, "substation", x + 2.5, 5)
    local from, to = mk(s, "steel-chest", x, -1.5), mk(s, "steel-chest", x, 0.5)
    from.insert{name = "iron-plate", count = 4800} mk(s, name, x, -0.5, {direction = defines.direction.north}) t.move[index] = {from = from, to = to}
  end

  -- Labs on the same research
  src(s, 0, 40) mk(s, "substation", 3, 40) t.labs = {}
  game.forces.player.technologies["automation-science-pack"].researched = true game.forces.player.technologies["steam-power"].researched = true game.forces.player.technologies["electronics"].researched = true
  game.forces.player.technologies["logistic-science-pack"].researched = true
  game.forces.player.research_all_technologies()
  game.forces.player.technologies["mining-productivity-3"].enabled = true
  local queue = {} for name, tech in pairs(game.forces.player.technologies) do if tech.level >= 1 and not tech.researched and #tech.research_unit_ingredients > 0 then queue[#queue + 1] = name end end
  table.sort(queue)
  for index, name in pairs{"lab", "ds-lutetium-lab"} do t.labs[index] = mk(s, name, 1.5 + index * 5, 44.5) end
  t.queue = queue
  local a, b = t.labs[1].prototype, t.labs[2].prototype
  local missing = {} local has = {} for _, input in pairs(b.lab_inputs) do has[input] = true end for _, input in pairs(a.lab_inputs) do if not has[input] then missing[#missing + 1] = input end end
  out("the lutetium lab takes every pack", #missing == 0 and has["ds-relict-science-pack"], #b.lab_inputs .. " packs")
  L.info("speeds " .. a.get_researching_speed() .. " and " .. b.get_researching_speed())

  -- Drilling mud
  t.drills = {}
  for index, module in pairs{false, "ds-drilling-mud", "speed-module"} do
    local x = 100.5 + index * 20
    for dx = -2, 2 do for dy = -2, 2 do mk(s, "ds-deep-magnetite", x + dx, 0.5 + dy, {amount = 1000000, force = "neutral"}) end end
    src(s, x + 6, 6) mk(s, "substation", x + 6, 3)
    local d = mk(s, "ds-deep-drill", x, 0.5, {direction = defines.direction.north})
    local taken = module and d.get_module_inventory().insert{name = module, count = 3}
    t.drills[index] = d
    mk(s, "steel-chest", d.drop_position.x, d.drop_position.y)
    if module then out("the deep drill takes " .. module, taken == 3, taken) end
  end
  local wrong = {}
  for _, name in pairs{"assembling-machine-3", "electric-mining-drill", "big-mining-drill", "beacon", "lab", "ds-lutetium-lab", "electric-furnace", "rocket-silo", "ds-ore-centrifuge", "foundry"} do
    local m = mk(s, name, -100.5, -50.5) if m.get_module_inventory().can_insert{name = "ds-drilling-mud"} then wrong[#wrong + 1] = name end
    if not m.get_module_inventory().can_insert{name = "speed-module"} then wrong[#wrong + 1] = name .. " refuses speed" end m.destroy()
  end
  out("nothing else takes drilling mud, and speed modules still fit", #wrong == 0, serpent.line(wrong))

  -- Sampling kits: ore at 40, 100 and 140 tiles
  for index, x in pairs{40, 100, 140} do mk(s, "ds-" .. ({"magnetite", "galena", "bauxite"})[index], x + .5, -250.5, {amount = 1000, force = "neutral"}) end
  t.sampled = {} for _, kit in pairs{"ds-sampling-kit", "ds-thulium-sampling-kit"} do t.sampled[kit] = remote.call("refractorio", "sample", kit, s.index, {x = 0, y = -250}, {{-10, -260}, {200, -240}}) end
  local a1, b1 = serpent.line(t.sampled["ds-sampling-kit"]), serpent.line(t.sampled["ds-thulium-sampling-kit"])
  out("the kit reads 48 tiles", a1:find("magnetite") and not a1:find("galena"), a1) out("the thulium kit reads 120 tiles", b1:find("magnetite") and b1:find("galena") and not b1:find("bauxite"), b1)

  -- Generator on both fuels, driving more than it can
  t.gen = {}
  for index, name in pairs{"ds-plutonium-238", "ds-americium"} do
    local x = -60 + index * 25
    local g = mk(s, "ds-radioisotope-generator", x, 60) g.insert{name = name, count = 1} mk(s, "substation", x + 4, 60)
    local l = L.load(s, x + 4, 63, 5e6) l.energy = 0 t.gen[index] = {g = g, l = l, name = name}
  end
  local strong = mk(s, "ds-plutonium-generator", -60, 60) strong.insert{name = "ds-plutonium-238", count = 1} mk(s, "substation", -56, 60)
  local much = L.load(s, -56, 63, 1e7) much.energy = 0 t.gen[5] = {g = strong, l = much, name = "ds-plutonium-238 in its own", item = "ds-plutonium-238", mw = 3}
  out("the strong generator takes plutonium-238 only", not strong.can_insert{name = "ds-americium"} and not strong.can_insert{name = "uranium-fuel-cell"}, "")
  local g = t.gen[1].g out("the generator refuses other fuel", not g.can_insert{name = "uranium-fuel-cell"} and not g.can_insert{name = "coal"}, "")

  -- What decays in the fuel slot must not block the generator for good: an inserter clears it, another brings new fuel.
  t.old = mk(s, "ds-radioisotope-generator", 60.5, 100.5) mk(s, "substation", 64, 100) t.oldload = L.load(s, 64, 103, 5e6) t.oldload.energy = 0
  src(s, 64, 106)
  t.oldload.destroy() t.oldload = nil
  t.stock = mk(s, "steel-chest", 60.5, 104.5) t.waste = mk(s, "steel-chest", 60.5, 96.5)
  mk(s, "inserter", 60.5, 103.5, {direction = defines.direction.south}) mk(s, "inserter", 60.5, 97.5, {direction = defines.direction.south})
  t.old.insert{name = "ds-americium", count = 3}
  for index = 1, #t.old.get_fuel_inventory() do local stack = t.old.get_fuel_inventory()[index] if stack.valid_for_read then stack.spoil_tick = 120 end end
  -- Aquilo itself, with no heat anywhere
  local ice = game.planets.aquilo.create_surface() ice.request_to_generate_chunks({0, 0}, 1) ice.force_generate_chunk_requests()
  for _, o in pairs(ice.find_entities()) do o.destroy() end
  local floor = {} for x = -12, 12 do for y = -12, 12 do floor[#floor + 1] = {name = "concrete", position = {x, y}} end end ice.set_tiles(floor)
  local ig = mk(ice, "ds-radioisotope-generator", 0, 0) ig.insert{name = "ds-americium", count = 1} mk(ice, "medium-electric-pole", 3.5, 0.5) local il = L.load(ice, 5, 3, 5e6) il.energy = 0
  t.ice = {g = ig, l = il, name = "aquilo"}

  -- Heater
  t.heater = mk(s, "ds-polonium-heater", -100, 100) t.heater.insert{name = "ds-polonium", count = 1} t.heatpipe = mk(s, "heat-pipe", -100.5, 101.5) t.sidepipe = mk(s, "heat-pipe", -98.5, 99.5)

  -- Heat exchangers with all the heat and water they want
  t.boil = {}
  for index, name in pairs{"heat-exchanger", "ds-technetium-heat-exchanger"} do t.boil[index] = {b = mk(s, name, -100.5, 130 + index * 10), steam = 0} end

  -- Insulated pipes on a cold platform
  game.forces.player.unlock_space_platforms()
  local ps = L.platform("cold", "aquilo", 20).surface t.cold = {}
  for index, name in pairs{"heat-pipe", "ds-insulated-heat-pipe"} do
    local x = -30.5 + index * 15
    t.cold[index] = {pipe = mk(ps, name, x - 2, 12.5), m = mk(ps, "assembling-machine-3", x, 12.5)}
  end
  local cg = mk(ps, "ds-radioisotope-generator", 10, -12) cg.insert{name = "ds-americium", count = 1} mk(ps, "medium-electric-pole", 13.5, -12.5) local cl = L.load(ps, 15, -10, 5e6) cl.energy = 0
  t.gen[3] = {g = cg, l = cl, name = "space"}
  t.gen[4] = t.ice

  -- Deep uranium, on the real Nauvis
  local n = game.surfaces.nauvis t.n = n
  local list = {} for x = -9000, 9000, 3000 do for y = -9000, 9000, 3000 do for _, d in pairs(remote.call("refractorio", "deep_cells", n.index, {x = x, y = y}, 1499)) do list[d.centre.x .. ":" .. d.centre.y] = d end end end
  local all, uranium, best = 0, 0, nil
  for _, d in pairs(list) do all = all + 1 if d.mineral == "uraninite" then uranium = uranium + 1 local r = d.centre.x ^ 2 + d.centre.y ^ 2 if r > 1200 ^ 2 and (not best or r < best.r) then best = {r = r, c = d.centre} end end end
  L.info(string.format("%d of %d deep deposits are uraninite, the one used here %.0f tiles from the start", uranium, all, math.sqrt(best.r)))
  out("about one deep deposit in eleven is uraninite", near(uranium / all, 1 / 11, 0.45), string.format("%.3f", uranium / all))
  t.u = best.c
  local cx, cy = math.floor(t.u.x / 32), math.floor(t.u.y / 32)
  n.request_to_generate_chunks(t.u, 3) n.force_generate_chunk_requests()
  for dx = -2, 2 do for dy = -2, 2 do remote.call("refractorio", "survey_chunk", n.index, "player", cx + dx, cy + dy) end end
end)

local function packs(lab) return lab.get_inventory(defines.inventory.lab_input).get_item_count("automation-science-pack") end
local function uraninite(t) return t.n.find_entities_filtered{name = "ds-deep-uraninite", position = t.u, radius = 40} end
script.on_event(defines.events.on_entity_damaged, function(e)
  for _, q in pairs(storage.t.shots) do if q.t == e.entity then q.n = q.n + 1 q.lost = q.lost + e.original_damage_amount q.final = e.final_damage_amount end end
  for _, q in pairs(storage.t.poison) do if q.t == e.entity and e.damage_type.name == "poison" then q.n = q.n + 1 q.each = e.original_damage_amount q.lost = q.lost + e.final_damage_amount end end
end)
script.on_event(defines.events.on_script_trigger_effect, function(e) storage.t.effect = e.effect_id end)
script.on_event(defines.events.on_tick, function(e)
  local t, k = storage.t, e.tick
  if k == 1 then
    local f = game.forces.player local started = false
    for _, name in pairs(t.queue) do if not started and f.technologies[name].enabled and f.add_research(name) then started = f.current_research ~= nil t.research = name end end
    for _, lab in pairs(t.labs) do for _, input in pairs(lab.prototype.lab_inputs) do lab.insert{name = input, count = 50} end end
  end
  for index, b in pairs(t.boil) do
    if b.b.valid then b.b.temperature = 900 b.b.set_fluid(1, {name = "water", amount = 200, temperature = 15}) local f = b.b.get_fluid(2) if k > 60 and k <= 660 then b.steam = b.steam + (f and f.amount or 0) end b.b.clear_fluid(2) end
  end
  if k == 60 then for _, c in pairs(t.cold) do c.pipe.temperature = 900 end end
  if k == 300 then
    local a, b = t.poison[1], t.poison[2]
    out("bromine poisons twice as hard", a.n > 5 and a.each == 8 and b.each == 16 and near(b.lost / a.lost, 2, 0.01), string.format("%.0f and %.0f damage in %d and %d puffs", a.lost, b.lost, a.n, b.n))
    local hit = {} for key, q in pairs(t.range) do hit[key] = q.g.get_item_count("firearm-magazine") < 10 end
    out("the gun turret reaches 18 tiles", hit[11] and not hit[12] and not hit[13], serpent.line{hit[11], hit[12], hit[13]}) out("the infrared turret reaches 26 tiles", hit[21] and hit[22] and not hit[23], serpent.line{hit[21], hit[22], hit[23]})
    local each = {} for index, q in pairs(t.shots) do each[index] = q.lost / q.n L.info(string.format("%s: %.1f a shot before armour, %.1f on a behemoth biter", q.name, each[index], q.final or 0)) end
    out("osmium rounds hit half as hard again as uranium", near(each[3] / each[2], 1.5, 0.01), string.format("%.2f", each[3] / each[2]))
  end
  if k == 600 then
    out("polonium heats pipes on every side", t.heater.temperature > 18 and t.heatpipe.temperature > 18 and t.sidepipe.temperature > 18, string.format("heater %.0f, pipes %.0f and %.0f °C", t.heater.temperature, t.heatpipe.temperature, t.sidepipe.temperature))
    for index, q in pairs(t.gen) do
      local flow = q.g.burner.remaining_burning_fuel q.left = flow q.at = k
    end
    t.moved = {} for index, q in pairs(t.move) do t.moved[index] = q.to.get_item_count("iron-plate") end
    -- Counted over the whole test, because a lab shows whole packs only.
    t.packs = {} for index, lab in pairs(t.labs) do t.packs[index] = packs(lab) end
    t.dug = {} for index, d in pairs(t.drills) do t.dug[index] = t.s.find_entities_filtered{name = "steel-chest", position = d.drop_position, radius = 0.6}[1].get_item_count("ds-magnetite") end
    -- The survey saw nothing under its own feet.
    out("a radar's survey does not report deep uranium", #uraninite(t) == 0, #uraninite(t))
    t.man = mk(t.n, "character", 0, 0)
    -- Out of its reach, then inside it.
    t.man.teleport({t.u.x - 1050, t.u.y}) use("ds-radon-tracer", t.man, t.man.position.x, t.man.position.y)
  end
  if k == 300 then L.info("generator with decayed fuel: " .. serpent.line(t.old.get_fuel_inventory().get_contents()) .. " waste " .. serpent.line(t.waste.get_inventory(1).get_contents())) t.stock.insert{name = "ds-americium", count = 2} end
  if k == 1200 then L.info("later: " .. serpent.line(t.old.get_fuel_inventory().get_contents()) .. " burning " .. tostring(t.old.burner.currently_burning and t.old.burner.currently_burning.name.name))
    out("an inserter clears decayed fuel", t.waste.get_item_count("ds-neptunium") >= 1 and t.old.get_item_count("ds-americium") >= 1, t.waste.get_item_count("ds-neptunium")) end
  if k == 660 then local a, b = t.boil[1].steam, t.boil[2].steam out("the technetium exchanger makes twice the steam", near(b / a, 2, 0.03), string.format("%.1f and %.1f steam a second", a / 10, b / 10)) end
  if k == 900 then
    out("no uranium 1,050 tiles away", #uraninite(t) == 0, #uraninite(t))
    t.man.teleport({t.u.x - 950, t.u.y}) use("ds-radon-tracer", t.man, t.man.position.x, t.man.position.y)
  end
  if k == 1500 then
    for _, q in pairs(t.gen) do
      local watts = (q.left - q.g.burner.remaining_burning_fuel) / 15
      out("generator power, " .. q.name, near(watts, (q.mw or 1) * 1e6, 0.02) and q.g.status == defines.entity_status.working, string.format("%.2f MW, one lasts %.0f minutes", watts / 1e6, prototypes.item[(q.name == "space" or q.name == "aquilo") and "ds-americium" or q.item or q.name].fuel_value / watts / 60))
    end
    local patch = uraninite(t) local sum = 0 for _, r in pairs(patch) do sum = sum + r.amount end
    out("a tracer finds deep uraninite", #patch > 300, string.format("%d tiles with %.1f million", #patch, sum / 1e6))
    local tags = game.forces.player.find_chart_tags(t.n) local marked = 0 for _, tag in pairs(tags) do if tag.icon and tag.icon.name == "ds-deep-uraninite" then marked = marked + 1 end end
    out("the map shows it", marked >= 1, marked)
    -- Dig it with acid.
    if #patch > 0 then
      for _, o in pairs(t.n.find_entities_filtered{position = t.u, radius = 20}) do if o.type ~= "resource" then o.destroy() end end
      local d = mk(t.n, "ds-deep-drill", t.u.x + .5, t.u.y + .5) src(t.n, t.u.x + 9, t.u.y + 6) mk(t.n, "substation", t.u.x + 9, t.u.y)
      t.ud = d local c = mk(t.n, "steel-chest", d.drop_position.x, d.drop_position.y) t.uc = c
    end
  end
  if k == 1800 and t.uc then t.dry = t.uc.get_item_count("uranium-ore") t.ud.set_fluid(1, {name = "sulfuric-acid", amount = 100}) end
  if k == 2400 and t.uc then out("deep uraninite needs acid", t.dry == 0 and t.uc.get_item_count("uranium-ore") > 5, t.dry .. " without, " .. t.uc.get_item_count("uranium-ore") .. " with") end
  if k == 2460 then
    local rate = {} for index, q in pairs(t.move) do rate[index] = q.to.get_item_count("iron-plate") - t.moved[index] end
    out("the terbium inserter moves half as much again", near(rate[2] / rate[1], 1.5, 0.12), string.format("%d and %d plates in 31 seconds", rate[1], rate[2]))
    local dug = {} for index, d in pairs(t.drills) do dug[index] = t.s.find_entities_filtered{name = "steel-chest", position = d.drop_position, radius = 0.6}[1].get_item_count("ds-magnetite") - t.dug[index] end
    local base = t.drills[1]
    L.info("drilled " .. serpent.line(dug))
    -- Mining speed bonus of the force is zero for productivity only, so the ratio is the module's.
    out("three mud modules speed up a deep drill by 120%", near(dug[2] / dug[1], 2.2, 0.06), string.format("%.2f times", dug[2] / dug[1]))
  end
  if k == 7100 then L.info(string.format("heater at 118 seconds: %.0f °C, burning %s", t.heater.temperature, tostring(t.heater.burner.currently_burning ~= nil))) t.warm = t.heater.burner.currently_burning ~= nil end
  if k == 7300 then out("one polonium lasts two minutes", t.warm and t.heater.burner.currently_burning == nil, "")
    local heat = t.heater.temperature - 15 + t.heatpipe.temperature - 15 + t.sidepipe.temperature - 15
    out("and gives 240 MJ of heat", near(heat, 240, 0.03), string.format("%.0f MJ, heater at %.0f °C", heat, t.heater.temperature)) end
  if k == 9000 then
    local used = {} for index, lab in pairs(t.labs) do used[index] = t.packs[index] - packs(lab) end
    out("the lutetium lab works twice as fast", near(used[2] / used[1], 2, 0.12), string.format("%d and %d packs in 140 seconds", used[1], used[2]))
    local a, b = 900 - t.cold[1].pipe.temperature, 900 - t.cold[2].pipe.temperature
    out("an insulated pipe loses half the heat", a > 1 and near(b / a, 0.5, 0.02) and not t.cold[2].m.custom_status, string.format("%.1f and %.1f degrees", a, b))
    L.done()
  end
end)
