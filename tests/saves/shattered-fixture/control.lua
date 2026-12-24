-- Ships at and around the shattered planet in 0.1.1, where it was only a point to pass, then the same save in the current version.
local PLANET, EDGE, ROUTE = "shattered-planet", "solar-system-edge", "solar-system-edge-shattered-planet"
local function out(name, ok, info) log("TEST " .. (ok and "PASS " or "FAIL ") .. name .. " | " .. tostring(info)) end
local function platform(name, place, distance, records)
  local p = game.forces.player.create_space_platform{name = name, planet = "nauvis", starter_pack = "space-platform-starter-pack"} p.apply_starter_pack()
  local t = {} for x = -20, 20 do for y = -20, 20 do t[#t + 1] = {name = "space-platform-foundation", position = {x, y}} end end p.surface.set_tiles(t)
  p.space_location = place
  if distance then p.space_connection = ROUTE p.distance = distance end
  p.schedule = {current = 1, records = records}
  local engines = {} for x = -16, 16, 4 do engines[#engines + 1] = p.surface.create_entity{name = "thruster", position = {x, 23.5}, force = "player"} end
  p.paused = false
  return {p = p, engines = engines}
end
script.on_init(function()
  remote.call("space_finish_script", "set_no_victory", true)
  local f = game.forces.player
  for _, name in pairs({"promethium-science-pack", "stellar-discovery-solar-system-edge", "planet-discovery-aquilo"}) do f.technologies[name].researched = true end
  storage.ships =
  {
    parked = platform("parked", PLANET, nil, {{station = PLANET, wait_conditions = {{type = "item_count", compare_type = "and", condition = {first_signal = {name = "iron-gear-wheel"}, comparator = ">", constant = 5}}}}, {station = EDGE}}),
    collector = platform("collector", EDGE, 0.5, {{station = PLANET, wait_conditions = {{type = "item_count", compare_type = "and", condition = {first_signal = {name = "iron-gear-wheel"}, comparator = ">", constant = 5}}}}, {station = EDGE}})
  }
  storage.parked_hub = storage.ships.parked.p.hub
  storage.parked_hub.insert{name = "promethium-asteroid-chunk", count = 20}
end)
script.on_nth_tick(10, function(e)
  if e.tick == 0 then return end
  for _, q in pairs(storage.ships) do if q.p.valid and q.p.surface then
    for _, a in pairs(q.p.surface.find_entities_filtered{type = "asteroid"}) do a.destroy() end
    for _, g in pairs(q.engines) do if g.valid then g.set_fluid(1, {name = "thruster-fuel", amount = 1000}) g.set_fluid(2, {name = "thruster-oxidizer", amount = 1000}) end end
  end end
  if e.tick == 120 then game.server_save("before") log("TEST SAVED") end
  if storage.changed then
    local parked, collector, since = storage.ships.parked.p, storage.ships.collector.p, e.tick - storage.changed
    if since >= 300 and not storage.middle then
      storage.middle = true
      out("the ship is still parked", parked.space_location and parked.space_location.name == PLANET, "")
      out("the collector flies on", collector.space_connection and collector.space_connection.name == ROUTE and collector.distance > storage.distance and collector.schedule.current == 1, collector.distance)
      for _, p in pairs({parked, collector}) do p.hub.insert{name = "iron-gear-wheel", count = 10} end
      local pod = parked.hub.create_cargo_pod()
      pod.cargo_pod_destination = {type = defines.cargo_destination.surface, surface = game.planets[PLANET].surface}
    end
    if since >= 1400 and not storage.over then
      storage.over = true
      out("both turn for home when their cargo is there", parked.space_connection ~= nil and parked.schedule.current == 2 and collector.schedule.current == 2, parked.schedule.current .. " " .. collector.schedule.current)
      out("a pod from the old ship lands", storage.landed, "")
      log("TEST DONE")
    end
  end
end)
script.on_event(defines.events.on_cargo_pod_finished_descending, function(e) if e.cargo_pod.surface.name == PLANET then storage.landed = true end end)
script.on_configuration_changed(function(change)
  storage.changed = game.tick
  local moved = change.mod_changes["refractorio"]
  out("opened a save of 0.1.1", moved and moved.old_version == "0.1.1", serpent.line(moved))
  local parked, collector = storage.ships.parked.p, storage.ships.collector.p
  out("it is a planet now", game.planets[PLANET] ~= nil and prototypes.space_location[PLANET].type == "planet", "")
  out("and still open to the force", game.forces.player.is_space_location_unlocked(PLANET), "")
  out("the parked ship is there with its cargo", parked.valid and parked.space_location and parked.space_location.name == PLANET and storage.parked_hub.valid and storage.parked_hub.get_item_count("promethium-asteroid-chunk") == 20, "")
  out("its orders are kept", #parked.schedule.records == 2 and parked.schedule.records[1].station == PLANET and #parked.schedule.records[1].wait_conditions == 1, "")
  out("the ship on the way is there", collector.valid and collector.space_connection and collector.space_connection.name == ROUTE, collector.distance)
  storage.distance = collector.distance
  out("the discovery can be researched", game.forces.player.technologies["ds-discovery-shattered-planet"] ~= nil and not game.forces.player.technologies["ds-discovery-shattered-planet"].researched, "")
  local s = game.planets[PLANET].create_surface() s.request_to_generate_chunks({0, 0}, 3) s.force_generate_chunk_requests()
  out("ground and night", s.get_tile(0, 0).name:find("^ds%-crust") ~= nil and s.daytime == 0.5 and s.freeze_daytime, s.get_tile(0, 0).name)
end)
