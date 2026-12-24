-- ticks: 43210
-- Ships at the shattered planet: unarmed ones last twelve minutes in both calm orbits, the route is as full as in the
-- plain game, ships still turn around on the way, and platforms are as cold as in 0.1.
local L = require("lib")
local out = L.out
local PLANET, EDGE, ROUTE = "shattered-planet", "solar-system-edge", "solar-system-edge-shattered-planet"
-- Asteroids met by eight ships in 36,000 ticks of the plain game (2.1.28) at two places on the route: promethium and all others.
local plain = {[0.5] = {783, 482}, [0.9] = {1178, 163}}
script.on_init(function()
  remote.call("space_finish_script", "set_no_victory", true)
  local f = game.forces.player
  f.research_all_technologies() f.unlock_space_platforms()
  storage.t = {parked = {}, route = {}}
  local t = storage.t
  for _, place in pairs({PLANET, EDGE}) do for k = 1, 3 do
    local p = L.platform(place .. k, place, 10)
    t.parked[#t.parked + 1] = {p = p, place = place, tiles = p.surface.count_tiles_filtered{name = "space-platform-foundation"}, health = p.hub.health}
  end end
  for distance in pairs(plain) do for k = 1, 8 do
    local p = f.create_space_platform{name = distance .. "-" .. k, planet = "nauvis", starter_pack = "space-platform-starter-pack"} p.apply_starter_pack()
    p.space_location = "aquilo" p.space_connection = ROUTE p.distance = distance
    t.route[#t.route + 1] = {p = p, at = distance, promethium = 0, others = 0}
  end end
  -- A ship told to fly for ten seconds turns around on the way, as a promethium collector does; one that waits for cargo stays at the planet until it has it.
  local function ship(name, distance, conditions)
    local p = L.platform(name, EDGE, 20) p.space_connection = ROUTE p.distance = distance
    p.schedule = {current = 1, records = {{station = PLANET, wait_conditions = conditions}, {station = EDGE}}}
    local engines = {} for x = -16, 16, 4 do engines[#engines + 1] = p.surface.create_entity{name = "thruster", position = {x, 23.5}, force = "player"} end
    p.paused = false return {p = p, engines = engines}
  end
  t.collector = ship("collector", 0.5, {{type = "time", compare_type = "and", ticks = 600}})
  t.settler = ship("settler", 0.99995, {{type = "item_count", compare_type = "and", condition = {first_signal = {name = "ds-relict-science-pack"}, comparator = ">", constant = 9}}})
end)
script.on_event(defines.events.on_tick, function(e)
  local t, k = storage.t, e.tick
  if k % 30 == 0 and k <= 36000 then
    for _, q in pairs(t.route) do if q.p.valid and q.p.surface then
      for _, a in pairs(q.p.surface.find_entities_filtered{type = "asteroid"}) do
        if a.name:find("promethium") then q.promethium = q.promethium + 1 else q.others = q.others + 1 end a.destroy()
      end
      q.p.distance = q.at q.p.speed = 0
    end end
  end
  if k % 10 == 0 and k <= 3600 then for _, q in pairs({t.collector, t.settler}) do
    for _, a in pairs(q.p.surface.find_entities_filtered{type = "asteroid"}) do a.destroy() end
    for _, g in pairs(q.engines) do g.set_fluid(1, {name = "thruster-fuel", amount = 1000}) g.set_fluid(2, {name = "thruster-oxidizer", amount = 1000}) end
  end end
  if k == 3000 then
    local c, s = t.collector.p, t.settler.p
    out("a ship with a met condition turns around on the way", c.schedule.current == 2 and c.space_connection ~= nil, c.schedule.current .. " at " .. tostring(c.distance))
    out("a ship that waits for cargo arrives and stays", s.space_location ~= nil and s.space_location.name == PLANET, s.space_location and s.space_location.name)
    s.hub.insert{name = "ds-relict-science-pack", count = 10}
  end
  if k == 3600 then out("and leaves with it", t.settler.p.space_location == nil and t.settler.p.schedule.current == 2, t.settler.p.schedule.current) end
  if k == 36000 then
    for distance, want in pairs(plain) do
      local promethium, others = 0, 0
      for _, q in pairs(t.route) do if q.at == distance then promethium, others = promethium + q.promethium, others + q.others end end
      out("promethium at " .. distance .. " of the route as before", math.abs(promethium / want[1] - 1) < 0.12, promethium .. ", plain game " .. want[1])
      out("other asteroids there as before", math.abs(others / want[2] - 1) < 0.25, others .. ", plain game " .. want[2])
    end
  end
  if k == 43200 then
    for _, q in pairs(t.parked) do
      local alive = q.p.valid and q.p.surface and q.p.hub and q.p.hub.valid
      out("an unarmed ship lasts twelve minutes at " .. q.place, alive, alive and (q.p.surface.count_tiles_filtered{name = "space-platform-foundation"} .. " of " .. q.tiles .. " tiles, hub " .. q.p.hub.health .. " of " .. q.health))
      local degrees, want = remote.call("refractorio", "platform_temperature", q.p.index), q.place == PLANET and -210 or -180
      if q.place ~= t.last then t.last = q.place out("temperature at " .. q.place .. " as in 0.1", math.abs((degrees or 0) - want) < 1, degrees) end
    end
    L.done()
  end
end)
