-- ticks: 7300
-- Equipment tiers on the ground: every number a tooltip or a description gives, measured on working machines.
local L = require("lib")
local out, mk, src = L.out, L.mk, L.src
local function near(name, value, wanted, tolerance, extra)
  out(name, value ~= nil and math.abs(value - wanted) <= wanted * (tolerance or 0.02), string.format("%.4g, wanted %.4g %s", value or -1, wanted, extra or ""))
end
local function spoiled(chest) local s = chest.get_inventory(1)[1] return s.valid_for_read and s.spoil_percent or 1 end
local function per_tier(prefix, first, last) local names = {first} for n = 2, last or 3 do names[n] = prefix .. "-" .. n end return names end
local function used(pole, name) return pole.electric_network_statistics.output_counts[name] or 0 end
local function drawn(pole, name) return pole.electric_network_statistics.input_counts[name] or 0 end

script.on_init(function()
  storage.t = {} local t = storage.t
  local force = game.forces.player
  for _, name in pairs({"sulfur", "ds-thorium-fuel-cell", "ds-thorium-fuel-reprocessing", "ds-nuclear-reactor-4", "ds-nuclear-reactor-3"}) do force.recipes[name].enabled = true end
  local s = L.lab(2000) t.s = s
  s.request_to_generate_chunks({0, 0}, 27) s.force_generate_chunk_requests()
  for _, e in pairs(s.find_entities()) do e.destroy() end

  -- Upgrades in place
  for first, prefix in pairs({["thruster"] = "ds-thruster", ["solar-panel"] = "ds-solar-panel", ["chemical-plant"] = "ds-chemical-plant", ["electric-mining-drill"] = "ds-electric-mining-drill",
    ["laser-turret"] = "ds-laser-turret", ["ds-radiator"] = "ds-radiator", ["ds-refrigerated-chest"] = "ds-refrigerated-chest", ["ds-cryogenic-vault"] = "ds-cryogenic-vault", ["ds-prospector-radar"] = "ds-prospector-radar"}) do
    local a, b, c = prototypes.entity[first], prototypes.entity[prefix .. "-2"], prototypes.entity[prefix .. "-3"]
    out("upgrade chain of " .. first, a.next_upgrade == b and b.next_upgrade == c and a.fast_replaceable_group == b.fast_replaceable_group and b.fast_replaceable_group == c.fast_replaceable_group, a.fast_replaceable_group)
  end
  local place = 0
  for _, chain in pairs({{"solar-panel", "ds-solar-panel-2", "ds-solar-panel-3"}, {"chemical-plant", "ds-chemical-plant-2", "ds-chemical-plant-3"}, {"electric-mining-drill", "ds-electric-mining-drill-2", "ds-electric-mining-drill-3"},
    {"laser-turret", "ds-laser-turret-2", "ds-laser-turret-3"}, {"nuclear-reactor", "ds-nuclear-reactor-3", "ds-nuclear-reactor-4"}, {"ds-cryogenic-vault", "ds-cryogenic-vault-2", "ds-cryogenic-vault-3"},
    {"ds-prospector-radar", "ds-prospector-radar-2", "ds-prospector-radar-3"}}) do
    place = place + 20
    local first = mk(s, chain[1], place + .5, 700.5)
    local spot, good = first.position, true
    for n = 2, 3 do
      s.create_entity{name = chain[n], position = spot, force = "player", fast_replace = true, spill = false, raise_built = true}
      good = good and s.count_entities_filtered{name = chain[n], position = spot} == 1 and s.count_entities_filtered{name = chain[n - 1], position = spot} == 0
    end
    out(chain[1] .. " is replaced in place twice", good, "")
  end
  local heavy = {}
  for name, item in pairs(prototypes.item) do if name:find("^ds%-.*%-[234]$") and item.place_result and item.weight > 1000000 then heavy[#heavy + 1] = name end end
  out("a rocket lifts every tier", #heavy == 0, table.concat(heavy, " "))

  -- Drills: speed on endless ore, area on ore of one piece a tile
  t.drill, t.area = {}, {}
  for n, name in pairs(per_tier("ds-electric-mining-drill", "electric-mining-drill")) do
    for row, amount in pairs({100000, 1}) do
      local x, y = -300 + n * 30, -300 + row * 30
      for i = -7, 7 do for j = -7, 7 do s.create_entity{name = "stone", position = {x + i + .5, y + j + .5}, amount = amount} end end
      local drill = mk(s, name, x + .5, y + .5)
      local chest = mk(s, "steel-chest", x + .5, y - 1.5)
      mk(s, "substation", x + 4, y + 4) src(s, x + 7, y + 4)
      ;(row == 1 and t.drill or t.area)[n] = {drill, chest}
    end
  end
  -- Voltage
  t.volt = {}
  for i, spec in pairs({{"ds-electric-mining-drill-2", "small-electric-pole", true}, {"ds-electric-mining-drill-2", "medium-electric-pole", false}, {"ds-electric-mining-drill-3", "medium-electric-pole", true},
    {"ds-chemical-plant-2", "medium-electric-pole", false}, {"ds-chemical-plant-3", "medium-electric-pole", true}, {"ds-prospector-radar-2", "medium-electric-pole", false}, {"ds-prospector-radar-3", "medium-electric-pole", true}}) do
    local x = i * 30 mk(s, spec[2], x + 2.5, -299.5) src(s, x + 4, -297)
    t.volt[i] = {mk(s, spec[1], x + .5, -299.5), spec}
  end
  -- Chemical plants
  t.plant = {}
  for n, name in pairs(per_tier("ds-chemical-plant", "chemical-plant")) do
    local x = -300 + n * 200
    local plant = mk(s, name, x + .5, -599.5) plant.set_recipe("sulfur")
    local pole = mk(s, "substation", x + 4, -600) src(s, x + 7, -600)
    t.plant[n] = {plant, pole, x}
    local same = true
    for category in pairs(prototypes.entity["chemical-plant"].crafting_categories) do same = same and prototypes.entity[name].crafting_categories[category] end
    out(name .. " makes what the first one makes", same, "")
  end
  -- Solar panels by day and by night
  t.sun = {}
  for _, time in pairs({0, 0.5}) do
    local sky = game.create_surface("sky" .. time, {width = 200, height = 200, default_enable_all_autoplace_controls = false})
    sky.generate_with_lab_tiles = true sky.request_to_generate_chunks({0, 0}, 3) sky.force_generate_chunk_requests()
    sky.daytime = time sky.freeze_daytime = true
    for n, name in pairs(per_tier("ds-solar-panel", "solar-panel")) do
      local x = -60 + n * 30
      mk(sky, name, x + .5, .5) local pole = mk(sky, "medium-electric-pole", x + 3.5, .5) L.load(sky, x + 6, 1, 1e6)
      t.sun[time .. "/" .. n] = {pole, name}
    end
  end
  -- Robots: logistic ones carry over 46 tiles, construction ones build 40 tiles away
  t.robot, t.done = {}, {}
  for _, kind in pairs({"logistic-robot", "construction-robot"}) do
    for n, name in pairs(per_tier("ds-" .. kind, kind)) do
      local x, y = -400 + n * 150, kind == "logistic-robot" and 100 or 250
      local port = mk(s, "roboport", x, y) mk(s, "substation", x + 4, y) src(s, x + 7, y)
      port.energy = 1e8 port.get_inventory(defines.inventory.roboport_robot).insert{name = name, count = 1}
      local entry = {name = name, key = kind .. n}
      if kind == "logistic-robot" then
        mk(s, "passive-provider-chest", x - 23.5, y + .5).insert{name = "stone", count = 1}
        entry.chest = mk(s, "requester-chest", x + 23.5, y + .5)
        entry.chest.get_requester_point().get_section(1).set_slot(1, {value = "stone", min = 1})
      else
        mk(s, "passive-provider-chest", x + 3.5, y + 5.5).insert{name = "wooden-chest", count = 1}
        entry.at = {x + 45.5, y + .5}
        s.create_entity{name = "entity-ghost", inner_name = "wooden-chest", position = entry.at, force = "player"}
      end
      t.robot[#t.robot + 1] = entry
    end
  end
  -- Reactors
  t.reactor = {}
  for n, name in pairs({"nuclear-reactor", "ds-nuclear-reactor-3", "ds-nuclear-reactor-4"}) do
    local r = mk(s, name, -100 + n * 30 + .5, 0.5)
    r.insert{name = n == 3 and "ds-thorium-fuel-cell" or "uranium-fuel-cell", count = 5}
    out(name .. " refuses the other fuel", r.burner.inventory.can_insert{name = n == 3 and "uranium-fuel-cell" or "ds-thorium-fuel-cell"} == false, "")
    t.reactor[n] = r
  end
  t.pair = {mk(s, "nuclear-reactor", 50.5, 0.5), mk(s, "ds-nuclear-reactor-4", 55.5, 0.5)}
  t.pair[1].insert{name = "uranium-fuel-cell", count = 1} t.pair[2].insert{name = "ds-thorium-fuel-cell", count = 1}
  t.spent = mk(s, "ds-nuclear-reactor-4", 90.5, 0.5) t.spent.insert{name = "ds-thorium-fuel-cell", count = 10}
  local function works(name, x) mk(s, "substation", x + 4, 40) src(s, x + 7, 40) return mk(s, name, x + .5, 40.5) end
  t.cells = works("assembling-machine-3", 0) t.cells.set_recipe("ds-thorium-fuel-cell")
  t.cells.insert{name = "iron-plate", count = 10} t.cells.insert{name = "ds-thorium", count = 19} t.cells.insert{name = "ds-uranium-233", count = 1}
  t.again = works("centrifuge", 30) t.again.set_recipe("ds-thorium-fuel-reprocessing")
  t.build = {}
  for n = 3, 4 do
    local m = works("assembling-machine-3", n * 30) local r = prototypes.recipe["ds-nuclear-reactor-" .. n] m.set_recipe(r.name) t.build[n] = m
    for _, i in pairs(r.ingredients) do
      if i.type == "item" then m.insert{name = i.name, count = i.amount} else out("an assembler holds the helium for reactor " .. n, m.insert_fluid{name = i.name, amount = i.amount} >= i.amount - 0.01, i.amount) end
    end
  end
  -- Laser turrets: one for damage, two for reach
  t.turret, t.reach = {}, {}
  local function target(x, y) local b = s.create_entity{name = "behemoth-biter", position = {x, y}, force = "enemy"} b.disabled_by_script = true return b end
  for n, name in pairs(per_tier("ds-laser-turret", "laser-turret")) do
    local x = -400 + n * 120
    mk(s, name, x, 400) local pole = mk(s, "substation", x + 4, 400) src(s, x + 7, 400)
    t.turret[n] = {name = name, pole = pole, biter = target(x, 385)}
    t.reach[n] = {}
    for i, distance in pairs({26, 29, 32}) do
      local turret = mk(s, name, x, 400 + i * 120) mk(s, "substation", x + 4, 400 + i * 120) src(s, x + 7, 400 + i * 120) turret.energy = 1e6
      t.reach[n][i] = target(x, 400 + i * 120 - distance - 0.6)
    end
  end
  -- Cold storage
  t.cold = {}
  local plain = mk(s, "steel-chest", 200.5, 200.5) plain.insert{name = "yumako", count = 50} t.cold.plain = plain
  for row, source in pairs({"ds-refrigerated-chest", "ds-cryogenic-vault"}) do
    for n, name in pairs(per_tier(source, source)) do
      local x, y = 200 + n * 20, 200 + row * 20
      mk(s, "substation", x + 4, y) src(s, x + 7, y)
      local chest = mk(s, name, x + .5, y + .5) chest.insert{name = "yumako", count = 50} t.cold[name] = chest
    end
  end
  t.swap = mk(s, "ds-refrigerated-chest", 300.5, 200.5) t.swap.insert{name = "yumako", count = 33}
  -- Radars
  t.radar, t.scan = {}, {}
  for n, name in pairs(per_tier("ds-prospector-radar", "ds-prospector-radar")) do
    local wide, x = game.create_surface("wide" .. n, {width = 4000, height = 4000, default_enable_all_autoplace_controls = false}), 0
    wide.generate_with_lab_tiles = true wide.request_to_generate_chunks({0, 0}, 3) wide.force_generate_chunk_requests()
    for i = 0, 9 do wide.create_entity{name = "stone", position = {45.5 + i, .5}, amount = 5000} end
    local radar = mk(wide, name, x + .5, .5) mk(wide, "substation", x + 4, 0) src(wide, x + 7, 0)
    t.radar[n] = radar t.scan[radar.unit_number] = {n = n, count = 0, far = 0}
    local p = prototypes.entity[name]
    local range = p.get_max_distance_of_sector_revealed("normal")
    near(name .. " range", range, 24 * 1.5 ^ (n - 1), 0.001)
  end
end)

script.on_event(defines.events.on_sector_scanned, function(event)
  local entry = storage.t.scan[event.radar.unit_number] if not entry then return end
  entry.count = entry.count + 1
  local dx, dy = event.chunk_position.x - math.floor(event.radar.position.x / 32), event.chunk_position.y - math.floor(event.radar.position.y / 32)
  entry.far = math.max(entry.far, math.abs(dx), math.abs(dy))
end)

script.on_event(defines.events.on_tick, function(e)
  local t, k = storage.t, e.tick
  if k % 30 == 0 then
    for _, p in pairs(t.plant) do p[1].insert{name = "iron-plate", count = 50} p[1].set_fluid(1, {name = "water", amount = 900}) p[1].set_fluid(2, {name = "petroleum-gas", amount = 900}) p[1].get_output_inventory().clear() end
    for _, c in pairs(t.s.find_entities_filtered{name = "ds-vault-chiller"}) do c.clear_fluid(2) c.set_fluid(1, {name = "fluoroketone-cold", amount = 190, temperature = -150}) end
  end
  for _, r in pairs(t.robot) do
    if not t.done[r.key] and (r.chest and r.chest.get_item_count("stone") > 0 or r.at and t.s.count_entities_filtered{name = "wooden-chest", position = r.at, radius = 0.5} > 0) then t.done[r.key] = k end
  end
  if k == 60 then
    for _, r in pairs(t.reactor) do r.temperature = 100 end
    t.heat0 = {} t.fuel0 = {} for n, r in pairs(t.reactor) do t.heat0[n] = r.temperature t.fuel0[n] = r.burner.remaining_burning_fuel end
    t.spent.burner.remaining_burning_fuel = 1000
  end
  if k == 600 then
    for _, v in pairs(t.volt) do out(v[2][1] .. (v[2][3] and " stops on a " or " runs on a ") .. v[2][2], v[1].disabled_by_script == v[2][3], "") end
    t.start = {}
    for name, chest in pairs(t.cold) do t.start[name] = spoiled(chest) end
    for n, d in pairs(t.drill) do t.start["drill" .. n] = d[2].get_item_count("stone") end
    for n, p in pairs(t.plant) do t.start["plant" .. n] = p[1].products_finished t.start["power" .. n] = drawn(p[2], p[1].name) end
    for time, p in pairs(t.sun) do t.start["sun" .. time] = used(p[1], p[2]) end
  end
  if k == 1860 then -- 30 seconds of heat
    local heat, burnt = {}, {}
    for n, r in pairs(t.reactor) do heat[n] = (r.temperature - t.heat0[n]) * 10 / 30 burnt[n] = (t.fuel0[n] - r.burner.remaining_burning_fuel) / 1e6 / 30 end
    near("the first reactor heats at 40 MW", heat[1], 40) near("the helium reactor heats at 90 MW", heat[2], 90) near("the thorium reactor heats at 160 MW", heat[3], 160)
    near("the helium reactor burns 60 MW of fuel for that", burnt[2], 60) near("the first one 40 MW", burnt[1], 40) near("the thorium one 160 MW", burnt[3], 160)
    near("different reactors help each other", t.pair[2].neighbour_bonus, 1)
    out("a spent thorium cell is left", t.spent.get_burnt_result_inventory().get_item_count("ds-depleted-thorium-fuel-cell") == 1, "")
    local heats = {prototypes.item["uranium-fuel-cell"].fuel_value, prototypes.item["ds-thorium-fuel-cell"].fuel_value} near("a thorium cell holds four times as much", heats[2] / heats[1], 4)
    t.again.insert{name = "ds-depleted-thorium-fuel-cell", count = 10}
  end
  if k == 6600 then
    -- Drills
    local rate = {} for n, d in pairs(t.drill) do rate[n] = (d[2].get_item_count("stone") - t.start["drill" .. n]) / 100 end
    near("drill 1 a second", rate[1], 0.5, 0.03) near("drill 2 a second", rate[2], 0.75, 0.03) near("drill 3 a second", rate[3], 1.125, 0.03)
    for n, want in pairs({25, 49, 81}) do near("drill " .. n .. " reaches so many tiles", t.area[n][2].get_item_count("stone"), want, 0) end
    -- Plants
    local made, energy = {}, {}
    for n, p in pairs(t.plant) do
      made[n] = p[1].products_finished - t.start["plant" .. n]
      energy[n] = (drawn(p[2], p[1].name) - t.start["power" .. n]) / made[n] / 1000
    end
    near("plant 2 speed", made[2] / made[1], 1.5) near("plant 3 speed", made[3] / made[1], 2.25)
    near("plant 2 power for a batch", energy[2] / energy[1], 1, 0.03) near("plant 3 power for a batch", energy[3] / energy[1], 1, 0.03)
    local dirt = {}
    for n, p in pairs(t.plant) do dirt[n] = 0 for i = -5, 5 do for j = -5, 5 do dirt[n] = dirt[n] + t.s.get_pollution{p[3] + i * 32, -600 + j * 32} end end dirt[n] = dirt[n] / p[1].products_finished end
    if dirt[1] > 0 then near("plant 2 pollution for a batch", dirt[2] / dirt[1], 0.5, 0.1) near("plant 3 pollution for a batch", dirt[3] / dirt[1], 0.25, 0.1)
    else out("pollution measured", false, "none") end
    -- Sun
    for n, kw in pairs({60, 90, 135}) do
      local function power(time) local p = t.sun[time .. "/" .. n] return (used(p[1], p[2]) - t.start["sun" .. time .. "/" .. n]) / 100 / 1000 end
      near("panel " .. n .. " by day, kW", power(0), kw) local night = ({0, 0.15, 0.3})[n]
      out("panel " .. n .. " at night, kW", math.abs(power(0.5) - kw * night) < 0.5, power(0.5))
    end
    -- Robots
    for _, kind in pairs({"logistic-robot", "construction-robot"}) do
      local d = t.done L.info(kind .. " arrives after " .. tostring(d[kind .. 1]) .. " " .. tostring(d[kind .. 2]) .. " " .. tostring(d[kind .. 3]) .. " ticks")
      if d[kind .. 1] and d[kind .. 2] and d[kind .. 3] then near(kind .. " 2 is faster", d[kind .. 1] / d[kind .. 2], 1.5, 0.12) near(kind .. " 3 is faster", d[kind .. 1] / d[kind .. 3], 2.25, 0.15)
      else out(kind .. " arrived", false, "") end
    end
    -- Thorium cells
    local spent = t.again.get_output_inventory()
    out("ten spent cells give back the uranium-233 and nine thorium", spent.get_item_count("ds-uranium-233") == 1 and spent.get_item_count("ds-thorium") == 9, serpent.line(spent.get_contents()))
    out("which make ten cells with ten more thorium", t.cells.get_output_inventory().get_item_count("ds-thorium-fuel-cell") == 10, "")
    for n, m in pairs(t.build) do out("reactor " .. n .. " can be built", m.products_finished == 1, L.SN[m.status]) end
    -- Cold storage
    local plain = spoiled(t.cold.plain) - t.start.plain
    for name, want in pairs({["ds-refrigerated-chest"] = 1 / 4, ["ds-refrigerated-chest-2"] = 1 / 6, ["ds-refrigerated-chest-3"] = 1 / 9, ["ds-cryogenic-vault"] = 1 / 10, ["ds-cryogenic-vault-2"] = 1 / 15, ["ds-cryogenic-vault-3"] = 1 / 22.5}) do
      near(name .. " spoil speed", (spoiled(t.cold[name]) - t.start[name]) / plain, want, 0.02)
    end
    -- Radars
    for unit, scan in pairs(t.scan) do L.info("radar " .. scan.n .. ": " .. scan.count .. " sectors, farthest " .. scan.far .. " chunks") end
    local counts = {} for _, scan in pairs(t.scan) do counts[scan.n] = scan.count end
    near("radar 2 scans twice as fast", counts[2] / counts[1], 2, 0.15) near("radar 3 four times", counts[3] / counts[1], 4, 0.15)
    for n, radar in pairs(t.radar) do out("radar " .. n .. " finds the ore", remote.call("refractorio", "survey", radar.surface.index, "player").totals.stone == 50000, "") end
  end
  -- Turrets: five seconds each, before anything dies
  if k == 60 then for _, q in pairs(t.turret) do q.health = q.biter.health q.power = drawn(q.pole, q.name) end end
  if k == 360 then
    local hurt, energy = {}, {}
    for n, q in pairs(t.turret) do hurt[n] = q.health - q.biter.health + 300 * q.biter.prototype.healing_per_tick energy[n] = (drawn(q.pole, q.name) - q.power) end
    L.info(string.format("turret damage in 5 s: %.0f %.0f %.0f, energy %.0f %.0f %.0f kJ", hurt[1], hurt[2], hurt[3], energy[1] / 1e3, energy[2] / 1e3, energy[3] / 1e3))
    near("turret 2 damage", hurt[2] / hurt[1], 1.5, 0.05) near("turret 3 damage", hurt[3] / hurt[1], 2.25, 0.05)
    near("turret 2 power", energy[2] / energy[1], 0.75, 0.1) near("turret 3 power", energy[3] / energy[1], 0.5625, 0.1)
    for n, seen in pairs({{false, false, false}, {true, false, false}, {true, true, false}}) do
      for i, distance in pairs({26, 29, 32}) do
        local biter = t.reach[n][i]
        out("turret " .. n .. (seen[i] and " hits" or " does not reach") .. " at " .. distance, (not biter.valid or biter.health < 2999) == seen[i], biter.valid and biter.health)
      end
    end
  end
  if k == 400 then
    -- A small attack on each. Six medium biters would overrun a single turret of the first tier
    for n, q in pairs(t.turret) do
      q.biter.destroy()
      for i = 1, 4 do t.s.create_entity{name = "medium-biter", position = {-407 + n * 120 + i * 2, 422}, force = "enemy"} end
    end
  end
  if k == 2700 then
    for n = 1, 3 do out("turret " .. n .. " kills an attack", t.s.count_entities_filtered{name = "medium-biter", position = {-400 + n * 120, 400}, radius = 40} == 0, "") end
  end
  -- Upgrading a chest keeps its contents and leaves one chiller
  if k == 1000 then
    local fresh = t.s.create_entity{name = "ds-refrigerated-chest-2", position = t.swap.position, force = "player", fast_replace = true, spill = false, raise_built = true}
    t.swap = fresh
  end
  if k == 1100 then
    local chillers = t.s.count_entities_filtered{name = "ds-chest-chiller", position = t.swap.position, radius = 1}
    out("an upgraded chest keeps its contents and one chiller", t.swap.get_item_count("yumako") == 33 and chillers == 1, t.swap.get_item_count("yumako") .. " " .. chillers)
  end
  if k == 7200 then L.done() end
end)
