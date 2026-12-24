-- ticks: 5610
-- The shattered planet: ground and ores on several seeds, cold, dark, steam from the core, debris and the shield, a rocket, the relict pack.
local L = require("lib")
local out, info, mk, src, SN = L.out, L.info, L.mk, L.src, L.SN
local PLANET = "shattered-planet"
local ores = {"ds-nickel-iron", "ds-olivine", "ds-platinum-ore", "ds-icy-crust", "ds-core-vent"}

-- Every tile that can be reached on foot from the landing place, inside a square.
local function reach(s, half)
  local solid, seen, queue = {}, {}, {0}
  local width = 2 * half + 1
  for x = -half, half do for y = -half, half do solid[(x + half) * width + y + half] = s.get_tile(x, y).name ~= "ds-crust-gap" end end
  queue[1] = half * width + half seen[queue[1]] = true
  local head = 1
  while queue[head] do
    local k = queue[head] head = head + 1
    local y = k % width
    for _, n in pairs({k - width, k + width, y > 0 and k - 1 or -1, y < width - 1 and k + 1 or -1}) do
      if solid[n] and not seen[n] then seen[n] = true queue[#queue + 1] = n end
    end
  end
  return function(p) local x, y = math.floor(p.x) + half, math.floor(p.y) + half return seen[x * width + y] end, #queue, width * width
end

local function check_ground(s, label)
  s.request_to_generate_chunks({0, 0}, 8) s.force_generate_chunk_requests()
  local gaps, land = s.count_tiles_filtered{name = "ds-crust-gap", area = {{-50, -50}, {50, 50}}}, s.count_tiles_filtered{name = "ds-crust-gap", area = {{-250, -250}, {250, 250}}}
  out("solid landing ground, " .. label, gaps == 0, gaps)
  out("gaps further out, " .. label, land > 25000 and land < 175000, string.format("%.0f%% open space", land / 2500))
  local walk, reached = reach(s, 250)
  local nearest, far, text = {}, {}, {}
  for _, name in pairs(ores) do
    local count, amount = 0, 0
    for _, e in pairs(s.find_entities_filtered{name = name, area = {{-250, -250}, {250, 250}}}) do
      local d = math.sqrt(e.position.x ^ 2 + e.position.y ^ 2)
      if walk(e.position) then nearest[name] = math.min(nearest[name] or 1e9, d) end
      if d < 80 then count = count + 1 amount = amount + e.amount else far[name] = (far[name] or 0) + 1 end
    end
    text[#text + 1] = string.format("%s %.0f away, %d near the landing with %.0fk, %d further", name, nearest[name] or -1, count, amount / 1000, far[name] or 0)
    out(name .. " within 60 tiles on foot, " .. label, (nearest[name] or 1e9) < 60 and count >= (name == "ds-core-vent" and 3 or 200), text[#text])
  end
  info(label .. ": " .. reached .. " tiles can be walked to within 250")
end

-- A tile near the start where this building fits and no ore is in the way.
local function spot(s, name, x, y) return s.find_non_colliding_position(name, {x, y}, 25, 1) end

script.on_init(function()
  remote.call("space_finish_script", "set_no_victory", true)
  storage.t = {} local t = storage.t
  local f = game.forces.player
  -- Either technology opens the way
  local other = game.create_force("other")
  out("closed at first", not f.is_space_location_unlocked(PLANET), "")
  f.technologies["ds-discovery-shattered-planet"].researched = true other.technologies["promethium-science-pack"].researched = true
  out("the discovery opens it", f.is_space_location_unlocked(PLANET), "") out("promethium science still opens the way", other.is_space_location_unlocked(PLANET), "")
  out("shield and smelting come with the discovery", f.recipes["ds-debris-shield"].enabled and f.recipes["ds-nickel-iron-smelting"].enabled, "")
  for _, name in pairs({"ds-core-heat", "ds-superalloy", "ds-deep-core-mining", "ds-relict-science-pack", "ds-discovery-shattered-planet"}) do
    local bad for _, i in pairs(f.technologies[name].research_unit_ingredients) do if i.name == "agricultural-science-pack" or i.name == "ds-relict-science-pack" then bad = i.name end end
    out(name .. " asks for no agricultural or relict pack", not bad, bad)
  end
  f.research_all_technologies()
  local loads = {} for _, name in ipairs({"ds-chromium", "ds-cobalt", "ds-superalloy", "ds-relict-science-pack", "ds-debris-shield", "ds-core-drill"}) do
    loads[#loads + 1] = name .. " " .. math.floor(1000000 / prototypes.item[name].weight) end
  info("one rocket carries " .. table.concat(loads, ", "))
  local planet = game.planets[PLANET]
  out("it is a planet at its old place", planet ~= nil and planet.prototype.type == "planet" and planet.prototype.fly_condition, planet.prototype.type)
  local s = planet.create_surface() t.s = s
  check_ground(s, "seed " .. s.map_gen_settings.seed)
  for _, seed in pairs({777, 424242}) do
    local g = s.map_gen_settings g.seed = seed
    local copy = game.create_surface("copy" .. seed, g) check_ground(copy, "seed " .. seed) game.delete_surface(copy)
  end
  out("permanent night", s.freeze_daytime and not s.always_day and s.daytime == 0.5 and s.darkness > 0.8, s.darkness)
  for _, name in pairs({"rocket-silo", "cargo-landing-pad", "roboport", "heating-tower", "boiler", "foundry", "ds-core-tap", "spidertron"}) do
    out("can stand here: " .. name, s.can_place_entity{name = name, position = spot(s, name, 0, 0), force = "player"} , "") end
  out("nothing stands in open space", (function()
    for x = 90, 250 do if s.get_tile(x, 0).name == "ds-crust-gap" then return not s.can_place_entity{name = "steel-chest", position = {x + .5, .5}, force = "player", build_check_type = defines.build_check_type.manual} end end end)(), "")
  local gap for x = 90, 250 do if s.get_tile(x, 0).name == "ds-crust-gap" then gap = x break end end
  out("foundation bridges a gap", s.can_place_entity{name = "tile-ghost", inner_name = "foundation", position = {gap + .5, .5}, force = "player", build_check_type = defines.build_check_type.manual_ghost}, gap)

  -- Everything else is built on a cleared field with the planet's own properties.
  local g = s.map_gen_settings
  for _, e in pairs(s.find_entities_filtered{type = "resource", area = {{-32, -32}, {32, 32}}}) do e.destroy() end
  src(s, 0, 0, 5e9) mk(s, "substation", 0, 3) mk(s, "substation", -16, 3) mk(s, "substation", 16, 3) mk(s, "substation", 0, 20) mk(s, "substation", -16, 20) mk(s, "substation", 16, 20) mk(s, "substation", 0, -14) mk(s, "substation", 16, -14) mk(s, "substation", -16, -14)
  -- cold and warm assembler
  t.cold = mk(s, "assembling-machine-3", -20.5, -4.5) L.craft(t.cold, "iron-gear-wheel", 200)
  t.tower = mk(s, "heating-tower", -8.5, -4.5) t.tower.insert{name = "coal", count = 50} t.tower.temperature = 600
  t.warm = mk(s, "assembling-machine-3", -11.5, -4.5) L.craft(t.warm, "iron-gear-wheel", 200)
  t.solar = mk(s, "solar-panel", -26.5, 8.5) t.solar_pole = mk(s, "small-electric-pole", -28.5, 8.5) t.solar_battery = mk(s, "accumulator", -26, 11)
  -- relict science here and on Nauvis
  local lab = L.lab(400) src(lab, 0, 0) mk(lab, "substation", 0, 3)
  t.pack = {mk(s, "assembling-machine-3", -8.5, -7.5), mk(lab, "assembling-machine-3", -4.5, 4.5)}
  for _, m in pairs(t.pack) do L.craft(m, "ds-relict-science-pack", 6) end
  -- core steam: one vent, a tap, a heater beside it, a turbine
  local vent = s.create_entity{name = "ds-core-vent", position = {12.5, -4.5}, amount = 1200000}
  t.tap = mk(s, "ds-core-tap", 12.5, -4.5)
  t.tank = {}
  -- drills
  t.drills = {}
  for i, name in pairs({"big-mining-drill", "ds-core-drill"}) do
    local x = i == 1 and -20.5 or 20.5
    for dx = -11, 11 do for dy = -11, 11 do if s.can_place_entity{name = "ds-nickel-iron", position = {x + dx, 25.5 + dy}} then s.create_entity{name = "ds-nickel-iron", position = {x + dx, 25.5 + dy}, amount = 1000} end end end
    local d = mk(s, name, x, 25.5) t.drills[i] = {d = d, chest = mk(s, "steel-chest", d.drop_position.x, d.drop_position.y)}
    local heat = mk(s, "heating-tower", x + (i == 1 and -4 or 4), 25.5) heat.insert{name = "coal", count = 50} heat.temperature = 600 t.drills[i].heat = heat
  end
  -- rocket
  t.silo = mk(s, "rocket-silo", 0.5, 11.5)
  t.silo_heat = mk(s, "heating-tower", 6.5, 11.5) t.silo_heat.insert{name = "coal", count = 50} t.silo_heat.temperature = 600
  t.silo.rocket_parts = t.silo.prototype.rocket_parts_required - 1
  L.craft(t.silo, "rocket-part", 2)
  t.ship = L.platform("parked", PLANET, 12)
  t.damage = {}
end)

local function bombard(count)
  local hits = 0
  for _ = 1, 5000 do if remote.call("refractorio", "shattered_strike") then hits = hits + 1 if hits == count then return end end end
end
script.on_event(defines.events.on_rocket_launched, function(e) storage.t.launched = e.rocket_silo and e.rocket_silo.surface.name end)
script.on_event(defines.events.on_tick, function(e)
  local t, k = storage.t, e.tick
  if not t or not t.s then return end
  local s = t.s
  if k == 10 then
    out("a new surface does not start the hour", remote.call("refractorio", "shattered_state").landed == nil, "")
    local pod = t.ship.hub.create_cargo_pod() pod.insert{name = "iron-plate", count = 10}
    pod.cargo_pod_destination = {type = defines.cargo_destination.surface, surface = s, position = {-24, -24}, land_at_exact_position = true}
  end
  if k == 100 then
    -- the tap's outlet
    local outlet = t.tap.get_fluid_box_pipe_connections(1)[1]
    local p = outlet.target_position
    t.heater = mk(s, "ds-core-heater", p.x + 1, p.y - 1)
    info("tap outlet " .. p.x .. "," .. p.y .. ", heater " .. (t.heater and t.heater.position.x or "?"))
  end
  if k == 90 then local fluid = t.tap.get_fluid(1) out("a vent gives steam of 500 degrees", fluid and fluid.temperature == 500, serpent.line(fluid)) end
  if k % 60 == 0 and k < 2800 then for _, m in pairs({t.cold, t.warm}) do m.insert{name = "iron-plate", count = 300} m.get_output_inventory().clear() end end
  if k == 600 then for _, d in pairs(t.drills) do d.from = d.chest.get_inventory(1).get_item_count() d.ground = 0 for _, r in pairs(s.find_entities_filtered{name = "ds-nickel-iron", area = {{d.d.position.x - 12, 13}, {d.d.position.x + 12, 38}}}) do d.ground = d.ground + r.amount end end end
  if k == 2400 then
    out("a cold machine freezes", t.cold.frozen and t.cold.products_finished < 10, SN[t.cold.status] .. " " .. t.cold.products_finished)
    out("a machine beside heat runs", not t.warm.frozen and t.warm.products_finished > 50, SN[t.warm.status] .. " " .. t.warm.products_finished)
    out("solar panels give nothing", t.solar_battery.energy < 1, t.solar_battery.energy)
    out("the relict pack is made here", t.pack[1].products_finished > 0, SN[t.pack[1].status]) local c = prototypes.recipe["ds-relict-science-pack"].surface_conditions
    local open = {} for name, p in pairs(game.planets) do local v = p.prototype.surface_properties.pressure or prototypes.surface_property.pressure.default_value if v >= c[1].min and v <= c[1].max then open[#open + 1] = name end end
    out("and on no other planet", #c == 1 and c[1].property == "pressure" and #open == 1 and open[1] == PLANET, serpent.line(open) .. " at pressure " .. s.get_property("pressure"))
    local rate = {}
    for i, d in pairs(t.drills) do
      local left = 0 for _, r in pairs(s.find_entities_filtered{name = "ds-nickel-iron", area = {{d.d.position.x - 12, 13}, {d.d.position.x + 12, 38}}}) do left = left + r.amount end
      rate[i] = d.chest.get_inventory(1).get_item_count() - d.from d.drain = (d.ground - left) / math.max(1, rate[i])
    end
    out("the core drill digs three times as fast", rate[1] > 0 and math.abs(rate[2] / rate[1] - 3) < 0.35, rate[1] .. " and " .. rate[2] .. ", " .. SN[t.drills[2].d.status])
    out("and takes half as much from the ground", math.abs(t.drills[2].drain / t.drills[1].drain - 0.5) < 0.1, string.format("%.3f and %.3f", t.drills[1].drain, t.drills[2].drain))
    out("a tap runs without heating", not t.tap.frozen, SN[t.tap.status])
    out("steam heats the core heater", t.heater and t.heater.temperature > 40, t.heater and t.heater.temperature)
    out("a cargo pod starts the hour", remote.call("refractorio", "shattered_state").landed ~= nil, serpent.line(remote.call("refractorio", "shattered_state")))
    out("the silo builds a rocket", t.silo.rocket_silo_status == defines.rocket_silo_status.rocket_ready, t.silo.rocket_silo_status .. " " .. t.silo.rocket_parts)
    out("launch", t.silo.launch_rocket{type = defines.cargo_destination.station, station = t.ship.hub}, "")
    -- shift to just before the end of the first hour
    remote.call("refractorio", "shattered_landed_since", 60 * 60 * 60 - 300)
  end
  if k == 2640 then out("no debris in the first hour", remote.call("refractorio", "shattered_state").strikes == 0, "") end
  if k == 2820 then
    out("debris after an hour", remote.call("refractorio", "shattered_state").strikes >= 1, serpent.line(remote.call("refractorio", "shattered_state")))
    -- a field of buildings far from the rest, on its own surface, struck forty times
    for _, x in pairs(s.find_entities_filtered{force = "player"}) do if x.valid and x ~= t.silo and x.type ~= "cargo-pod" and not x.type:find("rocket") then x.destroy() end end
    t.field = {}
    for x = -9, 9, 3 do for y = -25, -10, 3 do for _, name in pairs({"transport-belt"}) do t.field[#t.field + 1] = mk(s, name, x + .5, y + .5) end end end
    t.count = #t.field
    for x = 1, 5 do t.field[#t.field + 1] = mk(s, "assembling-machine-3", x * 4 - 10.5, -28.5) end
    local before = remote.call("refractorio", "shattered_state").strikes
    bombard(40)
    out("forty rocks on their way", remote.call("refractorio", "shattered_state").strikes == before + 40, s.count_entities_filtered{name = "ds-falling-debris"})
  end
  if k == 3000 then
    local belts, machines, hurt = 0, 0, 0
    for i, b in pairs(t.field) do if b.valid then if i <= t.count then belts = belts + 1 else machines = machines + 1 if b.health < b.max_health then hurt = hurt + 1 end end end end
    out("debris breaks things", belts < t.count and belts > 0, belts .. " of " .. t.count .. " belts and " .. machines .. " of 5 machines left, " .. hurt .. " hurt")
    -- the same field under a shield
    for _, b in pairs(s.find_entities_filtered{force = "player"}) do if b.valid and b ~= t.silo and b.type ~= "cargo-pod" and not b.type:find("rocket") then b.destroy() end end
    src(s, 0, 0, 1e9) t.pole = mk(s, "substation", 0, -4)
    t.shield = mk(s, "ds-debris-shield", 4.5, -4.5) t.shield_heat = mk(s, "heating-tower", 7.5, -4.5) t.shield_heat.insert{name = "coal", count = 50} t.shield_heat.temperature = 600
    t.field = {} for x = -9, 9, 3 do for y = -25, -10, 3 do t.field[#t.field + 1] = mk(s, "transport-belt", x + .5, y + .5) end end
  end
  if k == 3600 then
    out("the shield runs and says so", not t.shield.frozen and t.shield.custom_status ~= nil, SN[t.shield.status] .. " " .. t.shield.energy .. " of " .. t.shield.electric_buffer_size)
    local n = remote.call("refractorio", "shattered_state")
    t.before = {n.strikes, n.stopped}
    bombard(40)
    n = remote.call("refractorio", "shattered_state")
    out("a shield stops all of forty", n.stopped - t.before[2] == 40 and n.strikes == t.before[1], n.stopped - t.before[2])
    local stats = t.pole.electric_network_statistics.get_flow_count{name = "ds-debris-shield", category = "input", precision_index = defines.flow_precision_index.five_seconds}
    out("and draws 10 MW", stats and math.abs(stats * 60 / 1e6 - 10) < 0.5, stats and stats * 60 / 1e6)
  end
  if k == 3780 then
    local left = 0 for _, b in pairs(t.field) do if b.valid and b.health == b.max_health then left = left + 1 end end
    out("nothing under it is hurt", left == #t.field, left .. " of " .. #t.field)
    -- no power, no shield
    for _, b in pairs(s.find_entities_filtered{name = "electric-energy-interface"}) do b.destroy() end
  end
  if k == 4000 then
    local n = remote.call("refractorio", "shattered_state")
    bombard(1)
    out("without power it stops nothing", remote.call("refractorio", "shattered_state").strikes == n.strikes + 1 and t.shield.custom_status == nil, SN[t.shield.status])
    remote.call("refractorio", "shattered_debris", false)
    remote.call("refractorio", "shattered_landed_since", 60 * 60 * 60) t.off = remote.call("refractorio", "shattered_state").strikes
  end
  if k == 4600 then
    out("the setting stops debris", remote.call("refractorio", "shattered_state").strikes == t.off, "")
    out("a rocket flies from here", t.launched == PLANET, tostring(t.launched) .. " " .. t.silo.rocket_silo_status)
    -- full turbine: three times a steam turbine
    local lab = game.surfaces["lab"] t.turbines = {}
    for i, name in pairs({"steam-turbine", "ds-superalloy-turbine"}) do
      local x = i * 40
      lab.request_to_generate_chunks({x, 60}, 2) lab.force_generate_chunk_requests()
      local g = mk(lab, name, x + .5, 60.5) mk(lab, "substation", x + 5, 60) L.load(lab, x + 5, 64, 50e6)
      t.turbines[i] = {g = g, made = 0}
    end
  end
  if k > 4600 then for _, q in pairs(t.turbines) do q.g.set_fluid(1, {name = "steam", amount = 200, temperature = 500}) if k > 5000 and k <= 5600 then q.made = q.made + q.g.energy_generated_last_tick end end end
  if k == 5600 then
    local a, b = t.turbines[1].made / 600 * 60 / 1e6, t.turbines[2].made / 600 * 60 / 1e6
    out("the superalloy turbine gives three times the power", math.abs(b / a - 3) < 0.05, string.format("%.2f and %.2f MW", a, b))
    L.done()
  end
end)
