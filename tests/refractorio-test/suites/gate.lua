-- ticks: 24600
-- beyond
-- The gate: bank, feeders, leak, prices, odds, opening, crossing, breaking, repair, cargo and the window.
local L = require("lib")
local out, mk = L.out, L.mk
local function call(name, ...) return remote.call("refractorio", "gate_" .. name, ...) end
local function close(a, b, share) return math.abs(a - b) <= math.abs(b) * share end
local TJ = 1e12
-- The line a feeder asks for, or a substation as long as there is no such tier.
local shared, elements = require("__refractorio__/shared"), require("__refractorio__/elements")
local function line_for(name)
  local tier, found = shared.machine_tiers[name], nil
  if not tier then return "substation" end
  for pole, t in pairs(shared.pole_tiers) do if t == tier and (not found or pole < found) then found = pole end end
  return found
end
local function plate_and_line(s, name, x, y, force, watts, quality)
  -- A feeder with a line and a source of its own.
  local f = mk(s, name, x + 0.5, y + 0.5, {force = force, quality = quality})
  mk(s, line_for(name), x + 3, y + 1, {force = force})
  local e = mk(s, "electric-energy-interface", x + 5, y + 1, {force = force})
  e.power_production, e.electric_buffer_size, e.energy = watts / 60, watts / 6, 0
  return f, e
end
local function gate_for(s, force, x) return mk(s, "ds-gate", x, 0, {force = force}) end
local function amount(list, name) local n = 0 for _, i in pairs(list) do if i.name == name then n = n + i.count end end return n end

-- A stand-in for a player's screen: it takes what the game's own elements take, and refuses anything else.
local gui = require("__refractorio__/scripts/gate-gui")
local common = {type = 1, name = 1, caption = 1, tooltip = 1, enabled = 1, visible = 1, style = 1, tags = 1, anchor = 1}
local own =
{
  frame = {direction = 1}, flow = {direction = 1}, ["scroll-pane"] = {horizontal_scroll_policy = 1, vertical_scroll_policy = 1, direction = 1}, table = {column_count = 1}, label = {}, button = {toggled = 1},
  ["sprite-button"] = {sprite = 1, toggled = 1}, checkbox = {state = 1}, radiobutton = {state = 1}, ["drop-down"] = {items = 1, selected_index = 1}, ["empty-widget"] = {}
}
local function element(spec, parent)
  assert(own[spec.type], "type " .. tostring(spec.type))
  for key in pairs(spec) do assert(common[key] or own[spec.type][key], spec.type .. " takes no " .. key) end
  local self = {type = spec.type, spec = spec, children = {}, style = {}, valid = true}
  for key, value in pairs(spec) do if key ~= "style" then self[key] = value end end
  function self.add(child) local new = element(child, self) self.children[#self.children + 1] = new return new end
  function self.clear() self.children = {} end
  function self.destroy() self.valid = false for i, c in pairs(parent.children) do if c == self then table.remove(parent.children, i) end end end
  return setmetatable(self, {__index = function(_, key) for _, c in pairs(self.children) do if rawget(c, "name") == key then return c end end end})
end
local function walk(e, visit) visit(e) for _, c in pairs(e.children) do walk(c, visit) end end
local function find(e, action, more) local found walk(e, function(c) if c.tags and c.tags.ds_gate == action and (not more or c.tags.element == more or c.tags.mode == more) then found = c end end) return found end

script.on_init(function()
  storage.t = {} local t = storage.t
  local s = L.lab(1000) t.s = s
  out("the gate refuses other planets", not s.can_place_entity{name = "ds-gate", position = {0, 0}, force = "player", build_check_type = defines.build_check_type.manual}, "pressure 1000, gravity 10")
  s.set_property("pressure", 20) s.set_property("gravity", 2)
  out("the gate stands at pressure 20, gravity 2", s.can_place_entity{name = "ds-gate", position = {0, 0}, force = "player", build_check_type = defines.build_check_type.manual}, "")
  for _, name in pairs{"far", "leaky", "lined", "climb", "steady", "strong", "breaker"} do game.create_force(name) end

  -- charging, each force with its own gate
  t.gate = gate_for(s, "player", 0)
  t.gates = {leaky = gate_for(s, "leaky", 120), lined = gate_for(s, "lined", 160), climb = gate_for(s, "climb", 200), steady = gate_for(s, "steady", -120), strong = gate_for(s, "strong", -200), far = gate_for(s, "far", 300), breaker = gate_for(s, "breaker", -300)}
  t.climb = plate_and_line(s, "ds-gate-feeder", 200, 20, "climb", 2e10, "legendary") -- quality must not make it draw more
  plate_and_line(s, "ds-gate-feeder", -120, 20, "steady", 2e10) plate_and_line(s, "ds-gate-feeder", -120, -40, "steady", 2e10)
  t.nb = plate_and_line(s, "ds-niobium-gate-feeder", -200, 20, "strong", 4e10)
  t.near_miss = plate_and_line(s, "ds-gate-feeder", 300, 61, "far", 2e10)
  -- a feeder on high voltage only
  t.wrong = mk(s, "ds-gate-feeder", -299.5, 20.5, {force = "breaker"}) mk(s, "substation", -297, 21, {force = "breaker"})
  local w = mk(s, "electric-energy-interface", -295, 21, {force = "breaker"}) w.power_production, w.electric_buffer_size = 1e8 / 60, 1e8
  call("set_bank", "leaky", TJ) call("set_bank", "lined", TJ)
  t.gates.lined.insert{name = "ds-gate-lining", count = 1}
  local ok = call("line", "lined") out("a lining is installed from the gate's storage", ok and t.gates.lined.get_item_count("ds-gate-lining") == 0, "")
  local again, why = call("line", "leaky") out("no lining, no upgrade", not again, serpent.line(why))
  call("set_bank", "steady", 5.4 * TJ) -- two feeders: 9 GW against 10% a minute
  call("set_bank", "strong", 10.8 * TJ)

  -- prices and advice
  out("feeders for 1.2, 4.8, 19.2 and 76.8 TJ", call("feeders_needed", "leaky", 1.2 * TJ, "ds-gate-feeder") == 1 and call("feeders_needed", "leaky", 4.8 * TJ, "ds-gate-feeder") == 2
    and call("feeders_needed", "leaky", 19.2 * TJ, "ds-gate-feeder") == 8 and call("feeders_needed", "leaky", 76.8 * TJ, "ds-gate-feeder") == 29, "superconducting 1, 2, 8, 29")
  out("the same with niobium", call("feeders_needed", "leaky", 4.8 * TJ, "ds-niobium-gate-feeder") == 1 and call("feeders_needed", "leaky", 19.2 * TJ, "ds-niobium-gate-feeder") == 2
    and call("feeders_needed", "leaky", 76.8 * TJ, "ds-niobium-gate-feeder") == 8 and call("feeders_needed", "lined", 76.8 * TJ, "ds-niobium-gate-feeder") == 5, "niobium 1, 2, 8, and 5 with a lining")

  -- odds: the exact chances against 40,000 draws, with and without swaying
  local gate = shared.gate
  for _, sway in pairs{{}, {"hassium", "bohrium", "oganesson"}, {"astatine"}} do
    local odds, seen, sum_good, sum_bad, pairs_met, repeats = call("odds", sway), {}, 0, 0, 0, 0
    local N, worst = 40000, 0
    for _ = 1, N do
      local r, here = call("roll", sway), {}
      if #r.good ~= 3 or #r.bad ~= 2 then repeats = repeats + 1 end
      for _, list in pairs{r.good, r.bad} do for _, name in pairs(list) do if here[name] then repeats = repeats + 1 end here[name] = true seen[name] = (seen[name] or 0) + 1 end end
      for name in pairs(here) do local o = gate.modifiers[name].opposite if o and here[o] then pairs_met = pairs_met + 1 end end
    end
    for name, chance in pairs(odds) do worst = math.max(worst, math.abs((seen[name] or 0) / N - chance)) end
    for _, m in pairs(gate.good) do sum_good = sum_good + odds[m.name] end for _, m in pairs(gate.bad) do sum_bad = sum_bad + odds[m.name] end
    local what = table.concat(sway, "+") if what == "" then what = "plain" end
    out("odds match the draws, " .. what, worst < 0.011, string.format("worst difference %.4f, richer ore %.3f", worst, odds["rich-ore"]))
    out("three good, two bad, no repeats, no opposed pairs, " .. what, repeats == 0 and pairs_met == 0 and close(sum_good, 3, 1e-9) and close(sum_bad, 2, 1e-9), string.format("%.3f and %.3f", sum_good, sum_bad))
  end
  local names, factors = {}, {}
  for _, e in pairs(elements) do if e.level == "name" then names[e.key] = true end end
  local good = true for _, e in pairs(gate.sway) do if not names[e.key] then good = false end names[e.key] = nil
    factors[e.modifier] = (factors[e.modifier] or 0) + 1 if e.factor == 2 and e.price ~= 0.1 or e.factor == 3 and e.price ~= 0.2 then good = false end end
  local each = true for _, m in pairs(gate.good) do if (factors[m.name] or 0) < 2 then each = false end end
  out("one table for all 21 elements, every good modifier in it", good and next(names) == nil and #gate.sway == 21 and each, #gate.sway)

  -- the real place
  local planet = game.planets["shattered-planet"]
  if planet then
    local p = planet.create_surface() p.request_to_generate_chunks({0, 0}, 4) p.force_generate_chunk_requests()
    local spots = 0
    for x = -96, 96, 8 do for y = -96, 96, 8 do if p.can_place_entity{name = "ds-gate", position = {x, y}, force = "player", build_check_type = defines.build_check_type.manual} then spots = spots + 1 end end end
    out("the shattered planet has room for a gate near the landing", spots > 0, spots .. " of 625 places tried")
    out("feeders and ports stand there too", p.find_non_colliding_position("ds-cargo-port", {0, 0}, 60, 1) and (function() for x = -60, 60, 4 do for y = -60, 60, 4 do if p.can_place_entity{name = "ds-gate-feeder", position = {x + .5, y + .5}, force = "player", build_check_type = defines.build_check_type.manual} then return true end end end end)(), "")
  end

  -- a second gate of one force goes away again
  t.second = mk(s, "ds-gate", 0, 100, {force = "player"})
end)

local function open_next(t, element, bank)
  call("set_bank", "player", bank)
  local ok, why = call("choose", "player", element)
  if not ok then return ok, why end
  return call("open", "player")
end

script.on_event(defines.events.on_tick, function(e)
  local t, k = storage.t, e.tick
  if k == 200 then
    out("one gate for each force", not t.second.valid and t.gate.valid and t.s.count_entities_filtered{name = "item-on-ground"} == 1, "the second one lies on the ground")
    out("bank capacity needs a gate", call("state", "player").bank == 0, "")
    -- choices and refusals
    local ok, why = call("open", "player") out("no opening with an empty bank", not ok, serpent.line(why))
    ok = call("sway", "player", "astatine") out("an undiscovered element cannot sway", not ok, "")
    if game.forces.player.technologies["ds-discovered-astatine"] then
      for _, key in pairs{"astatine", "hassium", "bohrium", "oganesson"} do game.forces.player.technologies["ds-discovered-" .. key].researched = true end
      local a, b, c = call("sway", "player", "astatine"), call("sway", "player", "hassium"), call("sway", "player", "bohrium")
      out("three discovered elements can sway", a and b and c, "") out("a fourth cannot", not call("sway", "player", "oganesson"), "")
      out("price with +10%, +20%, +10%", close(call("price", "player"), 1.2 * TJ * 1.4, 1e-9), call("price", "player") / TJ)
      for _, key in pairs{"astatine", "hassium", "bohrium"} do call("sway", "player", key) end
    end
    out("first price is 1.2 TJ", close(call("price", "player"), 1.2 * TJ, 1e-9), "")
    t.gate.insert{name = "ds-gate-igniter", count = 2, quality = "rare"} call("use_igniter", "player", true)
    out("an igniter takes 15% off", close(call("price", "player"), 1.02 * TJ, 1e-9), "")
    ok, why = open_next(t, "niobium", 1.1 * TJ)
    out("first opening, niobium", ok and close(call("state", "player").bank, 0.08 * TJ, 1e-6) and t.gate.get_item_count{name = "ds-gate-igniter", quality = "rare"} == 1, serpent.line{ok, why, call("state", "player").bank})
    ok = call("leave", t.gate, "player", "niobium") out("no crossing while it forms", not ok, "")
    -- the other three, for their prices
    local costs = {} for i, element in pairs{"zirconium", "thorium", "plutonium"} do local before = 100 * TJ costs[i] = open_next(t, element, before) and (before - call("state", "player").bank) / TJ end
    out("further openings cost 4.8, 19.2 and 76.8 TJ", close(costs[1], 4.8, 1e-6) and close(costs[2], 19.2, 1e-6) and close(costs[3], 76.8, 1e-6), serpent.line(costs))
    ok = open_next(t, "niobium", 400 * TJ) out("each element once", not ok, "") out("no fifth opening", call("price", "player") == nil and not call("open", "player"), "")
    call("set_bank", "player", 0)
  end
  if k == 1500 then t.ready_state = call("state", "player") local n = 0 for _, d in pairs(t.ready_state.dims) do if d.ready then n = n + 1 end end
    out("all four dimensions are ready within 22 seconds", n == 4, n)
    local near = true
    for _, d in pairs(t.ready_state.dims) do
      local ore = shared.gate.ores[d.element]
      local list = d.surface.find_entities_filtered{name = ore, position = {0, 0}, radius = 60} local sum = 0 for _, r in pairs(list) do sum = sum + r.amount end
      if #list < 500 then near = false end
      out(d.element .. ": ore beside the arrival", #list >= 500 and sum > 4.9e6, #list .. " tiles, " .. math.floor(sum / 1e5) / 10 .. " million, nearest " .. math.floor(math.sqrt((d.surface.find_entities_filtered{name = ore, position = {0, 0}, radius = 60, limit = 1}[1].position.x) ^ 2)))
      out(d.element .. ": return gate and solid ground", d.arrival.valid and not d.arrival.destructible and not d.arrival.prototype.mineable_properties.minable and d.surface.count_tiles_filtered{position = {0, 0}, radius = 60, collision_mask = "water_tile"} == 0, "")
      local free = 0 for _, place in pairs{{0, 10}, {0, -10}, {24, 0}, {-20, 0}} do if d.surface.can_place_entity{name = "car", position = place} then free = free + 1 end end L.info(d.element .. " free places " .. free .. "; " .. serpent.line(d.names))
      out(d.element .. ": three good and two bad", #d.good == 3 and #d.bad == 2, "")
      out(d.element .. ": other forces do not see it", game.forces.far.get_surface_hidden(d.surface) and not game.forces.player.get_surface_hidden(d.surface), "")
    end
    -- crossing with a body and a car
    call("set_bank", "player", 0.1 * TJ)
    local man = t.s.create_entity{name = "character", position = {0, 12}, force = "player"} man.insert{name = "iron-plate", count = 50}
    local ok, why = call("leave", man, "player", "niobium") out("leaving waits for the bank", not ok and man.surface == t.s, serpent.line(why))
    call("set_bank", "player", 1 * TJ)
    ok = call("leave", man, "player", "niobium")
    local d = t.ready_state.dims.niobium
    out("a character crosses with its things", ok and man.valid and man.surface == d.surface and man.get_item_count("iron-plate") == 50, serpent.line(man.position))
    out("the crossing took a tenth of the opening", close(call("state", "player").bank, 0.88 * TJ, 1e-6), call("state", "player").bank / TJ)
    out("arrival beside the return gate", math.sqrt(man.position.x ^ 2 + man.position.y ^ 2) < 15, "")
    ok = call("return", man, "player") out("and comes home", ok and man.surface == t.s and close(call("state", "player").bank, 0.76 * TJ, 1e-6) and not call("state", "player").broken, serpent.line(man.position))
    local driver = t.s.create_entity{name = "character", position = {10, 14}, force = "player"}
    local car = mk(t.s, "car", 14, 14) car.set_driver(driver) car.insert{name = "coal", count = 5} car.get_inventory(defines.inventory.car_trunk).insert{name = "steel-plate", count = 77}
    ok = call("leave", car, "player", "niobium") out("a car crosses with its driver and load", ok and car.surface == d.surface and car.get_driver() and car.get_driver().surface == d.surface and car.get_item_count("steel-plate") == 77, "")
    local spider = mk(t.s, "spidertron", 20, 20) call("set_bank", "player", 20 * TJ)
    ok = call("leave", spider, "player", "plutonium") out("a spidertron crosses, for 7.68 TJ", ok and spider.surface == t.ready_state.dims.plutonium.surface and close(call("state", "player").bank, 12.32 * TJ, 1e-6), "")
    local place, spot = call("respawn_place", d.surface.index)
    out("whoever dies there comes back at its return gate", place == d.surface and spot and math.sqrt(spot.x ^ 2 + spot.y ^ 2) < 15, serpent.line(spot))
    out("deaths elsewhere are left alone", call("respawn_place", t.s.index) == nil, "")
    man.destroy()

    -- silos and landing pads
    for _, name in pairs{"rocket-silo", "cargo-landing-pad"} do
      out("no " .. name .. " in a dimension", not d.surface.can_place_entity{name = name, position = {-30, 0}, force = "player", build_check_type = defines.build_check_type.manual}, "") end
    out("a silo still stands on Nauvis", (function() local n = game.surfaces.nauvis n.request_to_generate_chunks({0, 0}, 2) n.force_generate_chunk_requests() for x = -60, 60, 10 do for y = -60, 60, 10 do
      if n.can_place_entity{name = "rocket-silo", position = {x, y}, force = "player", build_check_type = defines.build_check_type.manual} then return true end end end end)(), "")

    -- short returns: broken as often as the bank is short. The bank holds 30%, so the chance is 70%.
    local broken, runs = 0, 400
    local soul = d.surface.create_entity{name = "character", position = {0, 20}, force = "player"}
    local always, empty = true, true
    for _ = 1, runs do
      call("set_bank", "player", 0.036 * TJ)
      if not call("return", soul, "player") then always = false end
      local st = call("state", "player")
      if st.bank ~= 0 then empty = false end
      if st.broken then
        broken = broken + 1
        for _, part in pairs(shared.gate.repair) do t.gate.insert{name = part[1], count = part[2]} end
        if not call("repair", "player") then always = false end
      end
      soul.teleport({0, 20}, d.surface)
    end
    out("a return always works", always, "") out("a short return empties the bank", empty, "")
    out("the gate breaks with the missing share, 70%", math.abs(broken / runs - 0.7) < 0.08, broken / runs)
    out("repairs take their parts", t.gate.get_item_count("ds-platinum") == 0 and t.gate.get_item_count("superconductor") == 0, "")
    call("set_bank", "player", 0) while not call("state", "player").broken do soul.teleport({0, 20}, d.surface) call("set_bank", "player", 0) call("return", soul, "player") end
    call("set_bank", "player", 5 * TJ)
    ok, why = call("leave", soul, "player", "niobium") out("a broken gate lets nobody out", not ok, serpent.line(why))
    soul.teleport({0, 20}, d.surface) out("but still home", call("return", soul, "player") and soul.surface == t.s, "")
    ok = call("repair", "player") out("no repair without parts", not ok, "") soul.destroy()

    -- cargo: ports at both ends, while the gate is still broken
    t.home_out, t.home_in = mk(t.s, "ds-cargo-port", 0, -12), mk(t.s, "ds-cargo-port", 6, -12)
    t.away_in, t.away_out = mk(d.surface, "ds-cargo-port", 0, -12), mk(d.surface, "ds-cargo-port", 6, -12)
    call("port", t.home_out, "niobium", "send") call("port", t.home_in, "niobium", "receive") call("port", t.away_in, nil, "receive") call("port", t.away_out, nil, "send")
    t.home_out.insert{name = "steel-plate", count = 4000}
    t.weight = prototypes.item["steel-plate"].weight
    t.away_out.insert{name = "ds-columbite", count = 100}
    t.away_out.insert{name = "bioflux", count = 10, quality = "rare"} t.spoil = t.away_out.get_inventory(1).find_item_stack{name = "bioflux", quality = "rare"} t.spoil.spoil_percent = 0.5
    t.d = d
  end
  if k == 1560 + 300 then
    out("no cargo through a broken gate", t.away_in.get_item_count("steel-plate") == 0 and t.home_in.get_item_count() == 0, "")
    for _, part in pairs(shared.gate.repair) do t.gate.insert{name = part[1], count = part[2]} end
    out("repaired from home", call("repair", "player") and not call("state", "player").broken, "")
    call("set_bank", "player", 0.2 * TJ)
  end
  if k == 1865 then t.b0, t.c0 = 0.2 * TJ, t.away_in.get_item_count("steel-plate") end
  if k == 1865 + 300 then
    local got = t.away_in.get_item_count("steel-plate") - t.c0
    out("cargo moves both ways", got > 0 and t.home_in.get_item_count("ds-columbite") == 100, got .. " steel of " .. t.weight .. " g")
    out("a port moves 100 kg a second", close(got * t.weight, 5 * 100000, 0.05), got * t.weight / 1000 .. " kg in 5 s")
    local b = t.home_in.get_inventory(1).find_item_stack{name = "bioflux", quality = "rare"}
    out("cargo keeps quality and freshness", b and b.count == 10 and b.spoil_percent > 0.5 and b.spoil_percent < 0.52, b and b.spoil_percent)
    local spent = t.b0 - call("state", "player").bank
    local leak = t.b0 * (1 - math.exp(-0.1 / 12))
    out("cargo costs 20 MJ a kilogram", close(spent - leak, ((got + t.c0) * t.weight + 100 * prototypes.item["ds-columbite"].weight + 10 * prototypes.item["bioflux"].weight) * 20000, 0.03), string.format("%.4f TJ for the cargo, %.4f TJ leaked", (spent - leak) / TJ, leak / TJ))
    call("set_bank", "player", 0.1205 * TJ)
    t.stop = t.away_in.get_item_count("steel-plate")
  end
  if k == 1865 + 600 then
    local moved = (t.away_in.get_item_count("steel-plate") - t.stop) * t.weight / 1000
    out("cargo leaves the price of a return", call("state", "player").bank < 0.12 * TJ and call("state", "player").bank > 0.118 * TJ and moved <= 25, string.format("%.4f TJ left after %.0f kg", call("state", "player").bank / TJ, moved))
    call("port", t.home_out, "niobium", "receive") call("set_bank", "player", 5 * TJ) t.stop = t.home_out.get_item_count("steel-plate")
    t.away_in.get_inventory(1).clear() t.away_in.insert{name = "rocket-silo", count = 1} call("port", t.away_in, nil, "send") t.home_in.get_inventory(1).clear() t.home_out.get_inventory(1).clear()
  end
  if k == 1865 + 900 then out("directions turn round, and a rocket silo fits through", t.home_in.get_item_count("rocket-silo") + t.home_out.get_item_count("rocket-silo") == 1, prototypes.item["rocket-silo"].weight / 1000 .. " kg") end

  -- the window, drawn on a stand-in for the screen
  if k == 2800 then
    -- The window code runs here with this mod's own copy of the gate's records.
    storage.gate = {forces = {[game.forces.player.index] = call("state", "player"), [game.forces.climb.index] = call("state", "climb")}, panels = {}, ports = {}, feeders = {}, deaths = {}, surplus = {}}
    storage.gate.ports[t.home_out.unit_number] = {entity = t.home_out, side = "home", element = "niobium", mode = "send", credit = 0}
    storage.gate.ports[t.away_in.unit_number] = {entity = t.away_in, side = "away", element = "niobium", mode = "receive", credit = 0}
    local screen = element({type = "frame"}) local player = {index = 1, gui = {relative = screen}}
    local keys = {} local function read(text) if type(text) == "table" then keys[text[1]] = true for i = 2, #text do read(text[i]) end end end
    local function draw(entity) gui.open(player, entity) gui.refresh(player) walk(screen, function(c) read(c.caption) read(c.tooltip) end) return #screen.children == 1 and screen.children[1] end
    local ok, why = pcall(function()
      local w = draw(t.gates.climb)
      out("the window has a button for every element", find(w, "choose", "niobium").toggled and find(w, "choose", "plutonium").enabled and find(w, "sway", "oganesson") and not find(w, "sway", "oganesson").enabled, "")
      out("and will not open an empty gate", not find(w, "open").enabled, serpent.line(find(w, "open").tooltip))
      local st = storage.gate.forces[game.forces.climb.index] local bank = st.bank st.bank = 2e12 gui.refresh(player)
      out("the button wakes up when the bank is full", find(screen, "open").enabled, "") st.bank = bank gui.refresh(player)
      w = draw(t.gate) out("a gate with every dimension open only travels", not find(w, "open") and find(w, "leave", "thorium"), "")
      storage.gate.forces[game.forces.player.index].broken = true w = draw(t.gate) out("a broken gate offers its repair", find(w, "repair") and not find(w, "leave", "niobium").enabled, "")
      draw(t.d.arrival) storage.gate.forces[game.forces.player.index].broken = false storage.gate.forces[game.forces.player.index].bank = 0.06 * TJ
      local v = gui.view(t.d.arrival) out("the return gate shows a chance of 50%", math.abs(v.chance - 0.5) < 1e-9, v.chance)
      w = draw(t.d.arrival) out("and has a way home", find(w, "return").enabled, "")
      w = draw(t.home_out) out("a port chooses among four dimensions", #find(w, "port-dimension").items == 4 and find(w, "port-mode", "send").state, "")
      w = draw(t.away_in) out("a port at a return gate serves its own", not find(w, "port-dimension") and find(w, "port-mode", "receive").state, "")
      gui.close(player) out("the window closes", #screen.children == 0 and next(storage.gate.panels) == nil, "")
    end)
    out("the windows draw", ok, why)
    local list = {} for key in pairs(keys) do list[#list + 1] = key end table.sort(list) log("LOCALEKEYS " .. table.concat(list, " "))
    storage.gate = nil
    local v = call("view", t.gates.climb)
    out("the window advises niobium and one feeder", v.advice == "niobium" and v.element == "niobium" and v.need_sc == 1 and v.need_nb == 1 and #v.sway == 21 and #v.elements == 4, "")
  end

  -- charging
  if k == 600 or k == 100 or k == 2400 then local f = t.climb L.info("climb " .. f.energy .. " net " .. tostring(f.electric_network) .. " " .. tostring(f.input_flow_limit) .. " towers " .. t.s.count_entities_filtered{name = "ds-superconducting-tower"} .. serpent.line(f.custom_status) .. " " .. call("state", "climb").feed) end
  if k == 600 then t.far = call("state", "far").bank t.c600, t.s600 = call("state", "climb").bank, call("state", "strong").bank end
  if k == 3600 then
    out("the bank leaks a tenth a minute", close(call("state", "leaky").bank, TJ * math.exp(-0.1), 0.002), call("state", "leaky").bank / TJ)
    out("with a lining 7%", close(call("state", "lined").bank, TJ * math.exp(-0.07), 0.002), call("state", "lined").bank / TJ)
    out("two feeders hold 5.4 TJ", close(call("state", "steady").bank, 5.4 * TJ, 0.01), call("state", "steady").bank / TJ)
    out("a niobium feeder holds 10.8 TJ", close(call("state", "strong").bank, 10.8 * TJ, 0.01), call("state", "strong").bank / TJ)
    out("a feeder 61 tiles away does nothing", call("state", "far").bank == 0, "")
    out("feeders draw 4.5 and 18 GW", close(call("state", "climb").feed, 4.5e9, 0.01) and close(call("state", "strong").feed, 18e9, 0.01), call("state", "climb").feed / 1e9 .. " and " .. call("state", "strong").feed / 1e9)
    t.guess = 3600 + call("time_to", "climb", 1.2 * TJ) * 60
    local saved = serpent.dump(call("state", "player"), {nocode = true}) L.info("size of the record " .. #saved)
  end
  if k > 3600 and k % 30 == 0 and not t.full and call("state", "climb").bank >= 1.2 * TJ then t.full = k end
  if k == 2400 and shared.machine_tiers["ds-gate-feeder"] then
    out("a feeder on the wrong voltage gives next to nothing", call("state", "breaker").bank < 5e9 and call("state", "breaker").feed == 0, call("state", "breaker").bank / 1e9 .. " GJ")
  end
  if k == 2900 then
    call("set_bank", "breaker", 2 * TJ) local ok = call("open", "breaker")
    out("two forces can open the same element", ok and call("state", "breaker").dims.niobium.surface ~= call("state", "player").dims.niobium.surface, "")
  end
  if k == 4000 then
    -- Forces that merge keep one gate, the lining and every dimension. A deleted surface frees its element and its place in the price list.
    t.merged = call("state", "breaker").dims.niobium.surface game.merge_forces("breaker", "far")
  end
  if k == 4060 then
    local st = call("state", "far") local gates = t.s.count_entities_filtered{name = "ds-gate", force = "far"}
    out("merged forces keep one gate and all dimensions", #st.order == 1 and gates == 1 and st.entity == t.gates.far and st.dims.niobium.ready and not game.forces.far.get_surface_hidden(t.merged), gates .. " gate, " .. #st.order .. " dimension")
    out("the second opening is dearer", close(call("price", "far"), 4.8 * TJ, 1e-9), "")
    game.delete_surface(t.merged)
  end
  if k == 4150 then
    local st = call("state", "far")
    out("a deleted dimension can be opened again, at its old price", #st.order == 0 and st.dims.niobium == nil and close(call("price", "far"), 1.2 * TJ, 1e-9), #st.order)
    local function clean(v, depth) if type(v) == "function" then return false end if type(v) == "table" and depth < 8 then for a, b in pairs(v) do if not clean(a, depth + 1) or not clean(b, depth + 1) then return false end end end return true end
    out("the record holds no functions", clean(call("state", "player"), 0), "")
  end
  if k == 22900 then
    out("one feeder fills 1.2 TJ in about 5.9 minutes", t.full and close(t.full, 600 * math.log(2.7 / 1.5) * 60, 0.02), t.full and t.full / 3600)
    out("the window's estimate was right", t.full and close(t.full, t.guess, 0.02), t.guess / 3600)
    out("steady after six minutes", close(call("state", "steady").bank, 5.4 * TJ, 0.01), call("state", "steady").bank / TJ)
    t.gates.leaky.destroy{raise_destroy = true}
  end
  if k == 22950 then out("a gate taken down loses its charge", call("state", "leaky").bank == 0 and call("state", "leaky").entity == nil, "")
    for _, name in pairs{"steady", "strong"} do call("set_bank", name, 2 * TJ) out("opened for " .. name, (call("open", name)), "") end
  end
  if k == 24400 then
    local d = call("state", "strong").dims.niobium t.double = d.surface t.stray = mk(d.surface, "car", 0, 14, {force = "strong"})
    game.merge_forces("strong", "steady")
  end
  if k == 24460 then
    local ok, why = call("return", t.stray, "steady")
    out("nobody is stranded when both forces have the same dimension", t.double.valid and ok and t.stray.surface == t.s, serpent.line{ok, why})
    L.done()
  end
end)
