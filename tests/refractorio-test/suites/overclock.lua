-- ticks: 2500
-- Overclocking: twice the speed for four times the power, on every machine, and it survives what players do to machines.
local L = require("lib")
local overclock = require("__refractorio__.scripts.overclock")
local out, mk = L.out, L.mk
local function on(e) return remote.call("refractorio", "overclocked", e) end
local function set(e, v) return remote.call("refractorio", "set_overclock", e, v) end
local function near(a, b, share) return math.abs(a - b) <= math.abs(b) * (share or 0.02) end
local T -- kept in storage, because the map is saved and loaded between the two halves

-- A machine at work on a line of its own, and its twin
local function pair(s, key, name, recipe, x, y, o)
  T[key] = {}
  for i = 1, 2 do
    local m = mk(s, name, x + i * 24, y, {quality = o and o.quality})
    local pole = mk(s, o and o.pole or "substation", x + i * 24 - math.ceil(m.prototype.tile_width / 2) - 1, y) pole.get_wire_connector(L.C.pole_copper, true).disconnect_all() L.src(s, x + i * 24 - math.ceil(m.prototype.tile_width / 2) - 1.5, y - 2, 8e9)
    if recipe then m.force.recipes[recipe].enabled = true m.set_recipe(recipe) end
    if o and o.modules then m.get_module_inventory().insert(o.modules) end
    if o and o.setup then o.setup(m) end
    if i == 2 then set(m, true) end
    T[key][i] = {m = m, pole = pole}
  end
end
local function used(entry, name) return entry.pole.electric_network.parent_network.statistics.get_input_count{name = name, quality = entry.m.quality.name} end

script.on_init(function()
  local s = L.lab(2000)
  T = {} storage.t = T
  T.s = s
  -- Which machines take it
  local yes, no = 0, {}
  for name, p in pairs(prototypes.get_entity_filtered{{filter = "type", type = {"assembling-machine", "furnace", "lab", "mining-drill", "rocket-silo"}}}) do
    if not p.hidden then
      local e = s.create_entity{name = name, position = {-450 + yes * 14, -450}, force = "player"}
      if remote.call("refractorio", "can_overclock", name) then
        yes = yes + 1
        set(e, true)
        if not (near(e.speed_bonus, 1) and near(e.consumption_bonus, 3) and on(e)) then out("doubles " .. name, false, e.speed_bonus .. " " .. e.consumption_bonus) end
        set(e, false)
        if e.speed_bonus ~= 0 or e.consumption_bonus ~= 0 or on(e) then out("goes back " .. name, false, e.speed_bonus) end
      else no[#no + 1] = name end
      e.destroy()
    end
  end
  table.sort(no)
  out("every machine can be overclocked and set back", yes == 39, yes)
  out("only the gas vent and the biter spawner cannot", table.concat(no, " ") == "captive-biter-spawner ds-gas-vent", table.concat(no, " "))
  local vent = mk(s, "ds-gas-vent", -480, -480)
  out("the vent refuses", not set(vent, true) and not on(vent), "")

  -- Measured speed and power
  local gears = {setup = function(m) m.insert{name = "iron-plate", count = 200} end}
  pair(s, "plain", "assembling-machine-2", "iron-gear-wheel", -400, 0, gears)
  pair(s, "first", "assembling-machine-1", "iron-gear-wheel", -300, 0, gears)
  pair(s, "best", "assembling-machine-3", "engine-unit", -200, 0, {quality = "legendary", setup = function(m) for _, i in pairs({"steel-plate", "iron-gear-wheel", "pipe", "pipe"}) do m.insert{name = i, count = 60} end end})
  pair(s, "fast", "assembling-machine-2", "iron-gear-wheel", -100, 0, {modules = {name = "speed-module", count = 2}, setup = gears.setup})
  pair(s, "thrifty", "assembling-machine-2", "iron-gear-wheel", 0, 0, {modules = {name = "efficiency-module", count = 2}, setup = gears.setup})
  pair(s, "floor", "assembling-machine-3", "iron-gear-wheel", 0, -60, {modules = {name = "efficiency-module-3", count = 4, quality = "legendary"}, setup = gears.setup})
  pair(s, "charger", "ds-cell-charger", "ds-charged-lead-cell", 100, 0, {pole = "ds-extra-high-substation", setup = function(m) m.insert{name = "ds-lead-cell", count = 2} end})
  pair(s, "accelerator", "ds-particle-accelerator", nil, 200, 0, {pole = "ds-superconducting-tower"})
  pair(s, "furnace", "stone-furnace", nil, 300, 0, {setup = function(m) m.insert{name = "stone", count = 50} m.insert{name = "coal", count = 20} end})
  -- Beacons and a dimension do not reach the machines that refuse them, overclocked or not
  local charger = T.charger[2].m
  mk(s, "beacon", charger.position.x, 6).insert{name = "speed-module-3", count = 2}
  local drill = mk(s, "burner-mining-drill", -400, 40) mk(s, "beacon", -400, 43).insert{name = "speed-module-3", count = 2} set(drill, true)
  T.drill, T.beaconed = drill, charger

  -- What players do to machines
  -- Modules and beacons that come and go
  T.swap = mk(s, "assembling-machine-3", -350, 60) set(T.swap, true) T.swap.insert{name = "efficiency-module-3", count = 4}
  local n = 0
  local function gear(name) n = n + 1 return mk(s, name or "assembling-machine-1", -420 + n * 10, 100, {recipe = "iron-gear-wheel"}) end
  local a = gear() set(a, true)
  local b = s.create_entity{name = "assembling-machine-2", position = a.position, force = "player", fast_replace = true, spill = false, raise_built = true}
  out("an upgrade in place keeps it", not a.valid and on(b) and near(b.speed_bonus, 1), b.speed_bonus)
  b.order_upgrade{force = "player", target = {name = "assembling-machine-3", quality = "rare"}}
  local c = b.apply_upgrade()
  T.upgraded = c
  local plain = gear()
  local plain2 = s.create_entity{name = "assembling-machine-2", position = plain.position, force = "player", fast_replace = true, spill = false, raise_built = true}
  out("an upgrade does not add it", not on(plain2) and plain2.speed_bonus == 0, "")
  local off = gear() set(off, true) set(off, false)
  local off2 = s.create_entity{name = "assembling-machine-2", position = off.position, force = "player", fast_replace = true, spill = false, raise_built = true}
  out("an upgrade does not bring it back", not on(off2), "")

  local f = gear("assembling-machine-2") set(f, true)
  local twin = f.clone{position = {f.position.x, 120}}
  out("a clone keeps it", twin and on(twin) and near(twin.speed_bonus, 1), "")
  local paste = overclock.events[defines.events.on_entity_settings_pasted]
  overclock.init() -- the test's own copy, for the calls below
  out("a tag from a blueprint is written", (function()
    local inv = game.create_inventory(1) inv[1].set_stack("blueprint")
    overclock.set(f, false) f.local_effect = {} overclock.set(f, true)
    local mapping = inv[1].create_blueprint{surface = s, force = "player", area = {{f.position.x - 1, f.position.y - 1}, {f.position.x + 1, f.position.y + 1}}}
    overclock.tag_blueprint(inv[1], mapping)
    T.stack = inv[1]
    return inv[1].get_blueprint_entity_tag(1, "ds-overclock") == true
  end)(), "")
  local g = gear("assembling-machine-3")
  paste{source = f, destination = g}
  out("copy and paste switches it on", overclock.is_on(g) and near(g.speed_bonus, 1), g.speed_bonus)
  local h = gear("assembling-machine-3")
  paste{source = h, destination = g}
  out("copy and paste switches it off", not overclock.is_on(g) and g.speed_bonus == 0, g.speed_bonus)
  local over = overclock.events[defines.events.on_blueprint_settings_pasted]
  over{entity = g, tags = {["ds-overclock"] = true}} local first = g.speed_bonus
  over{entity = g}
  out("a blueprint over a machine sets it", first == 1 and g.speed_bonus == 0, first)

  local moved = gear() overclock.set(moved, true) moved.teleport(1, 300)
  overclock.events[defines.events.script_raised_teleported]{entity = moved}
  local place = moved.surface_index .. ":" .. moved.position.x .. ":" .. moved.position.y
  out("a machine carried elsewhere is found there", storage.overclock.places[place] == moved.unit_number, "")
  -- The mod was taken out and is back
  local kept = gear() kept.local_effect = {speed = 1, consumption = 3} overclock.on_built(kept)
  out("an effect left from before is taken over", overclock.is_on(kept) and overclock.set(kept, false) and kept.speed_bonus == 0, "")

  -- A ghost from the blueprint, built
  local ghosts = T.stack.build_blueprint{surface = s, force = "player", position = {0, 200}, build_mode = defines.build_mode.forced}
  local ghost = ghosts[1]
  over{entity = ghost}
  out("the ghost shows it", ghost and overclock.is_on(ghost), "")
  local _, built = ghost.silent_revive{raise_revive = true}
  out("a blueprint keeps it", built and on(built) and near(built.speed_bonus, 1), built and built.speed_bonus)
  local loose = mk(s, "entity-ghost", 20, 200, {inner_name = "chemical-plant"})
  overclock.set(loose, true)
  _, built = loose.silent_revive{raise_revive = true}
  out("a ghost can be overclocked before it is built", on(built), "")
  loose = mk(s, "entity-ghost", 30, 200, {inner_name = "chemical-plant"})
  overclock.set(loose, true) overclock.set(loose, false)
  _, built = loose.silent_revive{raise_revive = true}
  out("and set back", not on(built), "")

  -- A machine that is destroyed leaves a ghost that remembers
  game.forces.player.create_ghost_on_entity_death = true
  local lost = gear("assembling-machine-2") set(lost, true) local where = lost.position
  lost.die("enemy")
  local left = s.find_entities_filtered{name = "entity-ghost", position = where}[1]
  out("a destroyed machine leaves a ghost that remembers", left and left.tags and left.tags["ds-overclock"] == true, "")
  if left then _, built = left.silent_revive{raise_revive = true} out("rebuilding keeps it", on(built), "") end
  -- Mined, and another one built there later
  T.mined = gear("assembling-machine-2") set(T.mined, true) T.where = T.mined.position T.mined.destroy()

  -- Many at once, and only one's own
  local many = {} for i = 1, 5 do many[i] = mk(s, "electric-furnace", 100 + i * 5, 200) end
  many[6] = mk(s, "electric-furnace", 140, 200, {force = "enemy"}) many[7] = mk(s, "iron-chest", 145, 200)
  local count, text = overclock.set_many({many[1], many[2], many[3], many[4], many[5], many[6]}, game.forces.player, true)
  out("the tool switches one's own machines", count == 5 and many[6].speed_bonus == 0 and text[3] == "2.7 MW", count .. " " .. tostring(text[3]))
  out("switching twice changes nothing", (overclock.set_many({many[1], many[2]}, game.forces.player, true)) == 0, "")
  out("power is written with its unit", overclock.watts(270000) == "270 kW" and overclock.watts(7.5e9) == "7.5 GW" and overclock.watts(150e6) == "150 MW", overclock.watts(270000))

  -- The key, the tool, the window and the blueprint, with a stand-in for the player, because a server has none
  local said, relative = {}, {}
  relative.add = function(o)
    local panel = {anchor = o.anchor, destroy = function() relative[o.name] = nil end}
    panel.add = function(c) panel[c.name] = c return c end
    relative[o.name] = panel return panel
  end
  local player = {force = many[1].force, gui = {relative = relative}, create_local_flying_text = function(o) said[#said + 1] = o.text[1] end, selected = nil}
  local real, handlers, e = game, overclock.events, defines.events
  game = setmetatable({get_player = function() return player end}, {__index = real})
  local chosen = many[1]
  overclock.set(chosen, false)
  player.selected = chosen handlers["ds-overclock"]{player_index = 1}
  out("the key switches a machine on", overclock.is_on(chosen) and said[#said] == "ds-overclock.on", said[#said])
  handlers["ds-overclock"]{player_index = 1}
  out("and off", not overclock.is_on(chosen) and said[#said] == "ds-overclock.off", said[#said])
  player.selected = many[6] handlers["ds-overclock"]{player_index = 1}
  out("not on another force's machine", said[#said] == "ds-overclock.cannot" and many[6].speed_bonus == 0, said[#said])
  local before = #said player.selected = many[7] handlers["ds-overclock"]{player_index = 1} player.selected = nil handlers["ds-overclock"]{player_index = 1}
  out("and does nothing elsewhere", #said == before, #said - before)
  handlers[e.on_player_selected_area]{player_index = 1, item = "ds-sampling-kit", entities = {chosen}}
  out("other tools do not overclock", not overclock.is_on(chosen), "")
  handlers[e.on_player_selected_area]{player_index = 1, item = "ds-overclock-tool", entities = {chosen}}
  local dragged = overclock.is_on(chosen)
  handlers[e.on_player_alt_selected_area]{player_index = 1, item = "ds-overclock-tool", entities = {chosen}}
  out("dragging switches on, and with Shift off", dragged and not overclock.is_on(chosen), "")
  handlers[e.on_gui_opened]{player_index = 1, entity = many[7]}
  out("a chest's window has no switch", relative["ds-overclock-panel"] == nil, "")
  handlers[e.on_gui_opened]{player_index = 1, entity = chosen} player.opened, player.opened_gui_type = chosen, defines.gui_type.entity
  local check = relative["ds-overclock-panel"]["ds-overclock-check"]
  check.state = true handlers[e.on_gui_checked_state_changed]{player_index = 1, element = check}
  out("the window switches a machine", overclock.is_on(chosen) and check.state, "")
  check.state = false handlers[e.on_gui_checked_state_changed]{player_index = 1, element = check}
  out("and back", not overclock.is_on(chosen) and not check.state, "")
  T.stack.set_stack("blueprint") overclock.set(chosen, true)
  -- An empty blueprint and other tools in the hand must not stop the game
  for _, name in pairs({"blueprint", "blueprint-book", "copy-paste-tool", "deconstruction-planner"}) do
    local inv = game.create_inventory(1) inv[1].set_stack(name)
    player.cursor_stack, player.blueprint_to_setup = inv[1], inv[1]
    handlers[e.on_player_setup_blueprint]{player_index = 1, stack = inv[1], mapping = {get = function() return {[1] = chosen} end}}
  end
  local p, mapping = chosen.position, nil
  mapping = T.stack.create_blueprint{surface = s, force = "player", area = {{p.x - 1, p.y - 1}, {p.x + 1, p.y + 1}}}
  handlers[e.on_player_setup_blueprint]{player_index = 1, stack = T.stack, mapping = {get = function() return mapping end}}
  out("a new blueprint is tagged", T.stack.get_blueprint_entity_tag(1, "ds-overclock") == true, "")
  game = real
  for name in pairs({assembling_machine_gui = 1, furnace_gui = 1, lab_gui = 1, mining_drill_gui = 1, rocket_silo_gui = 1}) do
    if not defines.relative_gui_type[name] then out("window " .. name, false, "") end
  end
end)

script.on_event(defines.events.on_tick, function(event)
  local k = event.tick
  T = storage.t
  if k == 30 then
    local r = prototypes.recipe["ds-discover-technetium"]
    for name in pairs(prototypes.recipe) do if not r and name:find("^ds%-discover%-") then r = prototypes.recipe[name] end end
    for i = 1, 2 do local m = T.accelerator[i].m m.force.recipes[r.name].enabled = true m.set_recipe(r.name) for _, x in pairs(r.ingredients) do if x.type == "item" then m.insert{name = x.name, count = x.amount * 2} else m.insert_fluid{name = x.name, amount = x.amount * 2} end end end
    local again = L.mk(T.s, "assembling-machine-2", T.where.x, T.where.y)
    out("a new machine on an old place starts normal", not on(again) and again.speed_bonus == 0, "")
    out("a planned upgrade keeps it", on(T.upgraded) and near(T.upgraded.speed_bonus, 1) and T.upgraded.quality.name == "rare", T.upgraded.speed_bonus)
    out("beacons still miss a charger", T.beaconed.speed_bonus == 1 and T.beaconed.consumption_bonus == 3, T.beaconed.speed_bonus)
    out("beacons still miss a burner drill", T.drill.speed_bonus == 1 and T.drill.consumption_bonus == 3, T.drill.speed_bonus)
  end
  if k == 60 then
    out("new modules are followed: speed", near(T.swap.speed_bonus, 1), T.swap.speed_bonus)
    out("new modules are followed: power", near(T.swap.consumption_bonus, 4 * 0.2 - 1), T.swap.consumption_bonus)
    T.swap.get_module_inventory().clear() T.swap.insert{name = "speed-module-3", count = 4}
  end
  if k == 300 then
    out("and again: speed", near(T.swap.speed_bonus, 2 * 3 - 1), T.swap.speed_bonus)
    out("and again: power", near(T.swap.consumption_bonus, 4 * 3.8 - 1), T.swap.consumption_bonus)
    set(T.swap, false)
    out("off leaves only the modules", near(T.swap.speed_bonus, 2) and near(T.swap.consumption_bonus, 2.8), T.swap.speed_bonus)
  end
  local function progress(m) return m.products_finished + m.crafting_progress end
  if k == 100 then
    for _, p in pairs(T) do if type(p) == "table" and p[1] and p[1].m then for _, x in pairs(p) do x.p0, x.e0, x.t0 = progress(x.m), used(x, x.m.name), k x.f0 = x.m.burner and x.m.burner.remaining_burning_fuel + x.m.burner.inventory.get_item_count("coal") * 4e6 end end end
  end
  if k == 700 then
    local want = {plain = {2, 4}, first = {2, 4}, best = {2, 4}, charger = {2, 4}, accelerator = {2, 4}, furnace = {2, 4}, fast = {2, 4}, thrifty = {2, 4}, floor = {2, 4}}
    for key, w in pairs(want) do
      local r = {}
      for i, x in ipairs(T[key]) do
        local fuel = x.f0 and x.f0 - (x.m.burner.remaining_burning_fuel + x.m.burner.inventory.get_item_count("coal") * 4e6)
        r[i] = {speed = progress(x.m) - x.p0, watts = (fuel or used(x, x.m.name) - x.e0) / 10}
        -- The draw of a machine that stands still does not change
        if not fuel then r[i].watts = r[i].watts - (x.m.prototype.electric_energy_source_prototype.drain or 0) * 60 end
      end
      L.info(key .. " " .. L.SN[T[key][2].m.status] .. " " .. serpent.line(r))
      out(key .. ": speed times " .. string.format("%.2f", w[1]), near(r[2].speed / r[1].speed, w[1], 0.04), r[2].speed / r[1].speed)
      out(key .. ": power times " .. w[2], near(r[2].watts / r[1].watts, w[2], 0.04), r[2].watts / r[1].watts)
    end
    L.done()
  end
end)
