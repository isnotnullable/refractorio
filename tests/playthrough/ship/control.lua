-- One real ship flies back and forth between Nauvis and a planet and lives off the asteroids it catches.
-- Only the moving of items between machines is simplified: the hub is the store, and a script does what inserters would.
local CFG = require("config") -- {to = "vulcanus", radiators = 0, engines = 4, damage = 2, hours = 3}
local MOD = script.active_mods["refractorio"] ~= nil
local function say(t) log("SHIP " .. t) end
local S
local function mk(s, name, x, y, dir, recipe)
  local e = s.create_entity{name = name, position = {x, y}, direction = dir or 0, force = "player", raise_built = true}
  if not e then say("could not place " .. name .. " at " .. x .. "," .. y) return end
  if recipe then e.set_recipe(recipe) end
  return e
end
local function build()
  local f = game.forces.player
  local seen = {}
  local function learn(t) if seen[t] or not f.technologies[t] then return end seen[t] = true for p in pairs(f.technologies[t].prerequisites) do learn(p) end f.technologies[t].researched = true end
  for _, t in pairs(CFG.techs) do learn(t) end
  for k = 1, CFG.damage do learn("physical-projectile-damage-" .. k) learn("weapon-shooting-speed-" .. k) end
  f.unlock_space_platforms()
  local p = f.create_space_platform{name = "ship", planet = "nauvis", starter_pack = "space-platform-starter-pack"} p.apply_starter_pack()
  local s = p.surface
  local tiles = {}
  for x = -15, 14 do for y = -24, 22 do tiles[#tiles + 1] = {name = "space-platform-foundation", position = {x, y}} end end
  s.set_tiles(tiles)
  S = {p = p, s = s, hub = p.hub, machines = {}, turrets = {}, engines = {}, tank = {["thruster-fuel"] = 0, ["thruster-oxidizer"] = 0, water = 0}, seen = 0, slow = 0, tiles = #tiles, trips = 0, lost = {}}
  local N, D = defines.direction.north, defines.direction
  for _, x in pairs({-9, 0, 9}) do local c = mk(s, "asteroid-collector", x, -26, N) if c then S.machines[#S.machines + 1] = c S.collectors = S.collectors or {} table.insert(S.collectors, c) end end
  local c = mk(s, "asteroid-collector", -17, -12, D.west) if c then table.insert(S.collectors, c) end
  c = mk(s, "asteroid-collector", 16, -12, D.east) if c then table.insert(S.collectors, c) end
  for _, x in pairs({-13, -5, -3, 4, 6, 13}) do S.turrets[#S.turrets + 1] = mk(s, "gun-turret", x, -22) end
  for _, y in pairs({-17, -7, 1, 9, 17}) do S.turrets[#S.turrets + 1] = mk(s, "gun-turret", -14, y) S.turrets[#S.turrets + 1] = mk(s, "gun-turret", 14, y) end
  local function m(name, x, y, recipe) local e = mk(s, name, x, y, 0, recipe) if e then S.machines[#S.machines + 1] = e end return e end
  local row = {{"crusher", "metallic-asteroid-crushing"}, {"crusher", "carbonic-asteroid-crushing"}, {"crusher", "oxide-asteroid-crushing"}, {"crusher", "metallic-asteroid-crushing"}, {"crusher", "carbonic-asteroid-crushing"}, {"crusher", "oxide-asteroid-crushing"}}
  for i, r in pairs(row) do m(r[1], -12 + i * 4 - 0.5 - 2, -17.5, r[2]) end
  m("electric-furnace", 11.5, -17.5) 
  m("assembling-machine-2", -10.5, -12.5, "firearm-magazine") m("assembling-machine-2", 13.5 - 2, -8.5, "firearm-magazine")
  m("chemical-plant", -6.5, -12.5, "ice-melting") m("chemical-plant", -2.5, -12.5, "thruster-fuel") m("chemical-plant", 1.5, -12.5, "thruster-fuel")
  m("chemical-plant", 5.5, -12.5, "thruster-oxidizer") m("chemical-plant", 9.5, -12.5, "thruster-oxidizer")
  -- Power is given, because this test is about heat, asteroids and supplies, not about solar panels.
  local e = mk(s, "electric-energy-interface", 0, -5) if e then e.electric_buffer_size = 1e9 e.power_production = 5e6 / 60 end
  local n = 0
  for _, y in pairs({7, 10, 13, 16}) do for x = -11, 11, 3 do if n < 32 and not s.find_entities_filtered{area = {{x - 1.4, y - 1.4}, {x + 1.4, y + 1.4}}, limit = 1}[1] then mk(s, "solar-panel", x + 0.5, y + 0.5) n = n + 1 end end end
  for _, x in pairs({-10, -8, 8, 10}) do for _, y in pairs({-2, 0, 2}) do mk(s, "accumulator", x, y) end end
  for k = 1, CFG.radiators do local q = s.find_non_colliding_position(CFG.radiator or "ds-radiator", {-12 + (k * 4) % 24, -5 + math.floor(k / 6) * 25}, 30, 0.5) if q then mk(s, CFG.radiator or "ds-radiator", q.x, q.y) else say("no room for radiator " .. k) end end
  for k = 1, CFG.engines do S.engines[k] = mk(s, "thruster", -14 + k * 5 - 0.5, 25.5) end
  S.hub.insert{name = "piercing-rounds-magazine", count = CFG.ammo or 2000} S.hub.insert{name = "iron-ore", count = 200} S.hub.insert{name = "carbon", count = 200} S.hub.insert{name = "ice", count = 200}
  S.count0 = #s.find_entities_filtered{force = "player"}
  p.schedule = {current = 1, records = {{station = "nauvis", wait_conditions = {{type = "time", compare_type = "and", ticks = 60}}}, {station = CFG.to, wait_conditions = {{type = "time", compare_type = "and", ticks = 60}}}}}
  p.paused = false
  local what = {} for _, e in pairs(s.find_entities_filtered{force = "player"}) do what[e.name] = (what[e.name] or 0) + 1 end
  say("built " .. serpent.line(what))
end
local LIMIT = {["iron-ore"] = 300, ["iron-plate"] = 200, ["firearm-magazine"] = 400, carbon = 200, ice = 300} -- the hub is small and must not fill up
local function serve()
  local hub = S.hub
  if not (hub and hub.valid) then return false end
  local inv = hub.get_inventory(defines.inventory.hub_main)
  for _, c in pairs(S.collectors) do if c.valid then
    local o = c.get_output_inventory()
    for _, i in pairs(o.get_contents()) do -- Chunks do not stack, so the hub keeps six of a kind and the rest goes overboard.
      local n = math.min(i.count, 6 - inv.get_item_count(i.name)) if n > 0 then inv.insert{name = i.name, count = n} end o.remove{name = i.name, count = i.count} end
  end end
  for _, m in pairs(S.machines) do if m.valid and m.type ~= "asteroid-collector" then
    local o = m.get_output_inventory()
    if o then for _, i in pairs(o.get_contents()) do if i.name:find("chunk") and inv.get_item_count(i.name) >= 6 then o.remove{name = i.name, count = i.count} elseif inv.get_item_count(i.name) < (LIMIT[i.name] or 100) then local n = inv.insert{name = i.name, count = i.count} if n > 0 then o.remove{name = i.name, count = n} end end end end
    local r = m.type == "furnace" and prototypes.recipe["iron-plate"] or m.get_recipe()
    if r then
      for _, i in pairs(r.ingredients) do
        if i.type == "item" then
          local have = m.get_inventory(defines.inventory.crafter_input).get_item_count(i.name)
          local want = math.min(i.amount * 4 - have, inv.get_item_count(i.name))
          if want > 0 then inv.remove{name = i.name, count = m.insert{name = i.name, count = want}} end
        else
          local want = math.min(i.amount * 6 - m.get_fluid_count(i.name), S.tank[i.name] or 0)
          if want > 0 then S.tank[i.name] = S.tank[i.name] - m.insert_fluid{name = i.name, amount = want} end
        end
      end
      for _, q in pairs(r.products) do if q.type == "fluid" and S.tank[q.name] < 40000 then
        for k = 1, m.fluids_count do local g = m.get_fluid(k) if g and g.name == q.name then local got = m.remove_fluid(k, g.amount) if got then S.tank[q.name] = S.tank[q.name] + got.amount S.made = S.made or {} S.made[q.name] = (S.made[q.name] or 0) + got.amount end end end
      end end
    end
    S.seen = S.seen + 1 if m.disabled_by_script then S.slow = S.slow + 1 end
  end end
  for _, t in pairs(S.turrets) do if t.valid then
    local a = t.get_inventory(defines.inventory.turret_ammo)
    for _, kind in ipairs({"piercing-rounds-magazine", "firearm-magazine"}) do
      if a.is_empty() or a[1].name == kind and a[1].count < 8 then
        local g = math.min(10, inv.get_item_count(kind))
        if g > 0 then local n = a.insert{name = kind, count = g} if n > 0 then inv.remove{name = kind, count = n} S.shots = (S.shots or 0) + n end end
      end
    end
  end end
  for _, e in pairs(S.engines) do if e.valid then for name, amount in pairs(S.tank) do if name ~= "water" and amount > 1 then
    local want = math.min(300 - e.get_fluid_count(name), amount) if want > 0 then S.tank[name] = amount - e.insert_fluid{name = name, amount = want} end
  end end end end
  return true
end
local lost_at
script.on_event(defines.events.on_entity_died, function(ev) if S and ev.entity.surface == S.s and ev.entity.force.name == "player" then S.lost[ev.entity.name] = (S.lost[ev.entity.name] or 0) + 1 end end)
local over
script.on_event(defines.events.on_tick, function(ev)
  if over then return end
  if not S then build() S.t0 = ev.tick end
  local now = ev.tick - S.t0
  if now % 30 == 0 and S.p.valid and not serve() then say(string.format("END hub destroyed after %.1f min, trips %d", now / 3600, S.trips)) over = true log("SHIP DONE") return end
  if not S.p.valid then say(string.format("END ship destroyed after %.1f min, trips %d", now / 3600, S.trips)) over = true log("SHIP DONE") return end
  -- The captain leaves with full tanks and ammunition, and not before.
  if S.p.space_location then
    local need = S.p.space_location.name == "nauvis" and 28000 or 13500
    local ready = S.tank["thruster-fuel"] >= need and S.tank["thruster-oxidizer"] >= need and S.hub.get_item_count("piercing-rounds-magazine") + S.hub.get_item_count("firearm-magazine") >= (S.p.space_location.name == "nauvis" and 1500 or 500)
    -- At home, rockets bring new ammunition.
    if S.p.space_location.name == "nauvis" and now % 3600 == 0 then local have = S.hub.get_item_count("piercing-rounds-magazine") if have < (CFG.ammo or 2000) then S.hub.insert{name = "piercing-rounds-magazine", count = 100} S.sent = (S.sent or 0) + 100 end end
    if S.p.paused == ready then S.p.paused = not ready end
  end
  if now % 10 == 0 then
    local at = S.p.space_location and S.p.space_location.name
    if at ~= S.at then
      if at then
        S.trips = S.trips + 1
        local T = MOD and remote.call("refractorio", "platform_temperature", S.p.index)
        say(string.format("%.1f min: arrived at %s in %.1f min, top speed %.0f km/s, temperature %s, ammo %d, tanks fuel %.0f oxidizer %.0f, slowed %.0f%%, lost %s, tiles %d of %d", now / 3600, at, (now - (S.left or 0)) / 3600, (S.top or 0) * 60, T and string.format("%.0f", T) or "-", S.hub.get_item_count("piercing-rounds-magazine") + S.hub.get_item_count("firearm-magazine"), S.tank["thruster-fuel"], S.tank["thruster-oxidizer"], 100 * S.slow / math.max(1, S.seen), serpent.line(S.lost), S.s.count_tiles_filtered{name = "space-platform-foundation"}, S.tiles))
        S.slow, S.seen, S.top = 0, 0, 0
      else S.left = now say(string.format("%.1f min: left after %.1f min in orbit", now / 3600, (now - (S.came or 0)) / 3600)) end S.came = now
      S.at = at
    end
    S.top = math.max(S.top or 0, S.p.speed)
  end
  if now % (CFG.every or 18000) == (CFG.every or 18000) - 10 then say(string.format("%.1f min: at %s, hub " .. math.floor(S.hub.health or 0) .. ", lost " .. serpent.line(S.lost) .. ", speed %.0f, fuel %.0f oxidizer %.0f water %.0f, made %s, ammo %d, slowed %.0f%%, chunks %s", now / 3600, tostring(S.at or ("way " .. string.format("%.2f", S.p.distance or 0))), S.p.speed * 60, S.tank["thruster-fuel"], S.tank["thruster-oxidizer"], S.tank.water, serpent.line(S.made), S.hub.get_item_count("piercing-rounds-magazine") + S.hub.get_item_count("firearm-magazine"), 100 * S.slow / math.max(1, S.seen), serpent.line(S.hub.get_inventory(defines.inventory.hub_main).get_contents(), {comment = false}):gsub("count = ", ""):gsub("name = ", ""):gsub(", quality = \"normal\"", ""))) end
  if now % 18000 == 17990 then for _, c in pairs(S.collectors) do if c.valid then
    local st = "" for k, v in pairs(defines.entity_status) do if v == c.status then st = k end end
    say("slots free " .. S.hub.get_inventory(defines.inventory.hub_main).count_empty_stacks() .. " of " .. #S.hub.get_inventory(defines.inventory.hub_main) .. ", collector " .. st .. " " .. serpent.line(c.get_output_inventory().get_contents(), {comment = false}):gsub("count = ", ""):gsub("name = ", ""):gsub(", quality = \"normal\"", "")) end end end
  if now >= CFG.hours * 216000 - 200 then say("END time is up, trips " .. S.trips .. ", ammunition sent up " .. (S.sent or 0) .. ", lost " .. serpent.line(S.lost)) over = true log("SHIP DONE") end
end)
