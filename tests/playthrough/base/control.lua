-- One base on one planet, built from a plan that economy.py worked out: does it make science at the planned rate?
-- Machines, voltage, freezing and recipes are the game's own. A script does the work of inserters, and the ground's raw materials arrive at the planned rate.
local CFG = require("config") -- {planet, item, rate (a minute), minutes, techs, lines = {{recipe, machine, count, pole, runs a second}}, supply = {name = a minute}, convert = {{from, to, a minute}}}
local function say(t) log("BASE " .. t) end
local stock, machines, made = {}, {}, {}
local function learn(f) for _, t in pairs(CFG.techs) do if f.technologies[t] then f.technologies[t].researched = true end end end
local function build()
  local f = game.forces.player learn(f) game.map_settings.enemy_expansion.enabled = false
  local s = game.planets[CFG.planet].surface or game.planets[CFG.planet].create_surface()
  s.no_enemies_mode = true
  s.request_to_generate_chunks({0, 0}, 5) s.force_generate_chunk_requests()
  local tiles = {} for x = -150, 150 do for y = -150, 150 do tiles[#tiles + 1] = {name = "refined-concrete", position = {x, y}} end end
  s.set_tiles(tiles)
  for _, e in pairs(s.find_entities_filtered{area = {{-150, -150}, {150, 150}}}) do e.destroy() end
  local x, y = -120, -120
  for _, l in pairs(CFG.lines) do for _ = 1, l[3] do
    local e = s.create_entity{name = l[2], position = {x + 0.5, y + 0.5}, force = f, raise_built = true}
    if not e then say("ERROR could not place " .. l[2]) else
      if e.type ~= "furnace" then e.set_recipe(l[1]) end
      local box = e.bounding_box local side = box.right_bottom.x
      local pole = s.create_entity{name = l[4], position = {side + 1, y}, force = f, raise_built = true}
      for _, id in pairs({defines.wire_connector_id.pole_copper}) do pole.get_wire_connector(id, true).disconnect_all() end
      local power = s.create_entity{name = "electric-energy-interface", position = {side + 2, y + 3}, force = f, raise_built = true}
      power.power_production = 2e7 / 60 power.electric_buffer_size = 2e7
      local heat = CFG.planet == "aquilo" and s.create_entity{name = "heat-interface", position = {box.left_top.x - 0.5, y + 0.5}, force = f}
      if heat then heat.set_heat_setting{temperature = 500, mode = "exactly"} heat.temperature = 500 end
      -- Lightning collectors are not part of this test.
      e.destructible, pole.destructible, power.destructible = false, false, false
      machines[#machines + 1] = {e = e, r = prototypes.recipe[l[1]], n = 0, seen = 0, work = 0, start = e.products_finished}
    end
    x = x + 17 if x > 120 then x = -120 y = y + 15 end
  end end
  -- What the first few minutes take, brought along.
  for k, v in pairs(CFG.first) do stock[k] = v end
  if #machines == 0 then say("ERROR nothing to build") end
end
local STATUS = {} for k, v in pairs(defines.entity_status) do STATUS[v] = k end
-- Every line gets materials for a tenth more than its planned number of runs, so that none eats what another needs.
local budget = {}
local function serve(tick)
  for name, a in pairs(CFG.supply) do stock[name] = math.min((stock[name] or a) + a / 120, a * 4 + 50) end
  for _, c in pairs(CFG.convert) do local n = math.min(stock[c[1]] or 0, c[3] / 60) stock[c[1]] = (stock[c[1]] or 0) - n stock[c[2]] = (stock[c[2]] or 0) + n end
  for _, l in pairs(CFG.lines) do budget[l[1]] = math.min((budget[l[1]] or 1) + l[5] * 0.55, math.max(20, l[5] * 20)) end
  for _, m in pairs(machines) do
    local e, r = m.e, m.r
    if not e.valid then say("ERROR a machine is gone") m.e = nil else
    local out = e.get_output_inventory()
    if out then for _, i in pairs(out.get_contents()) do stock[i.name] = (stock[i.name] or 0) + i.count made[i.name] = (made[i.name] or 0) + i.count end out.clear() end
    for _, p in pairs(r.products) do if p.type == "fluid" then for k = 1, e.fluids_count do local g = e.get_fluid(k)
      if g and g.name == p.name then e.remove_fluid(k, g.amount) stock[p.name] = (stock[p.name] or 0) + g.amount made[p.name] = (made[p.name] or 0) + g.amount end end end end
    local runs = math.min(budget[r.name], 3 + 1 / r.energy)
    for _, i in pairs(r.ingredients) do
      local have = i.type == "item" and e.get_item_count(i.name) or i.type == "fluid" and e.get_fluid_count(i.name)
      if have >= i.amount * (3 + 1 / r.energy) then runs = 0 else runs = math.min(runs, (stock[i.name] or 0) / i.amount) end
    end
    runs = math.floor(runs)
    if runs > 0 then
      budget[r.name] = budget[r.name] - runs
      for _, i in pairs(r.ingredients) do
        local want = i.amount * runs
        local n = i.type == "item" and e.insert{name = i.name, count = want} or i.type == "fluid" and e.insert_fluid{name = i.name, amount = want, temperature = i.minimum_temperature}
        stock[i.name] = stock[i.name] - n
      end
    end
    if e.burner and e.burner.inventory.is_empty() then
      e.burner.inventory.insert{name = e.burner.fuel_categories["nutrients"] and "nutrients" or "coal", count = 10} end
    m.seen = m.seen + 1 if e.status == defines.entity_status.working then m.work = m.work + 1 end
    end
  end
end
script.on_event(defines.events.on_tick, function(ev)
  if ev.tick == 2 then build() end
  if ev.tick > 2 and ev.tick % 30 == 0 then serve(ev.tick) end
  if ev.tick % 36000 == 0 and ev.tick > 0 then
    local a = (made[CFG.item] or 0) - (CFG.last or 0) CFG.last = made[CFG.item] or 0
    say(string.format("%d min: %.1f %s a minute, planned %.1f", ev.tick / 3600, a / 10, CFG.item, CFG.rate))
  end
  if ev.tick == CFG.minutes * 3600 then
    local lines = {}
    for _, m in pairs(machines) do if m.e then local l = lines[m.r.name] or {n = 0, w = 0, s = {}} lines[m.r.name] = l l.n = l.n + 1 l.w = l.w + m.work / m.seen
      local st = m.e.disabled_by_script and "stopped by the mod" or STATUS[m.e.status] or "?" l.s[st] = (l.s[st] or 0) + 1 l.name = m.e.name end end
    for name, l in pairs(lines) do say(string.format("line %s: %d %s, working %.0f%%, at the end %s", name, l.n, l.name, 100 * l.w / l.n, serpent.line(l.s))) end
    local over = {} for k, v in pairs(stock) do if v > 500 and not CFG.supply[k] then over[#over + 1] = k .. " " .. math.floor(v) end end
    say("piled up: " .. table.concat(over, ", ")) say("DONE")
  end
end)
