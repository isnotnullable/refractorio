-- ticks: 22000
-- The platform relay and the beams between planets, measured on the grids at both ends.
local L = require("lib")
local out, mk = L.out, L.mk
local function call(name, ...) return remote.call("refractorio", name, ...) end
local function ground(name, half)
  local s = game.planets[name].surface or game.planets[name].create_surface()
  s.request_to_generate_chunks({0, 0}, 4) s.force_generate_chunk_requests()
  local tiles = {} for x = -half, half do for y = -half, half do tiles[#tiles + 1] = {name = "concrete", position = {x, y}} end end
  s.set_tiles(tiles)
  for _, e in pairs(s.find_entities_filtered{area = {{-half, -half}, {half, half}}, type = "character", invert = true}) do e.destroy() end
  return s
end
local function statistics(pole) return pole.electric_network.parent_network.statistics end
local TRANSMITTERS = {"ds-beam-transmitter", "ds-caesium-beam-transmitter", "ds-niobium-beam-transmitter"}
local function taken(pole, names) local n = 0 for _, name in pairs(names) do n = n + statistics(pole).get_input_count(name) end return n end
local function given(pole, name) return statistics(pole).get_output_count(name) end
local function use(load, w) load.power_usage = w / 60 load.electric_buffer_size = math.max(1, w / 60 * 4) end
local function near(a, b, share) return math.abs(a - b) <= math.max(b * (share or 0.01), 1e5) end
local function curve(k, s) return k * s / (k + s) end
local function mw(w) return string.format("%.1f MW", w / 1e6) end
local function sent() local t = storage.t return taken(t.home, TRANSMITTERS) + taken(t.nbpole, TRANSMITTERS) end

-- Each step: what is set up, then for 240 ticks what is measured after a pause of 660, in which the buffers settle
local steps =
{
  {name = "relay", set = function(t) use(t.far, 500e6) end,
    read = function(t) return taken(t.hv, {"ds-relay-ground-station"}), given(t.farpole, "ds-relay-receiver") end,
    check = function(t, a, b)
      out("relay takes 200 MW", near(a, 200e6), mw(a)) out("relay delivers 95% of 95%", near(b, 180.5e6), mw(b))
      out("receiver says so", t.farrec.custom_status.label[1] == "ds-relay.receiving", serpent.line(t.farrec.custom_status.label))
      out("station says so", t.station.custom_status.label[1] == "ds-relay.sending", serpent.line(t.station.custom_status.label))
    end},
  {name = "relay idle", set = function(t) use(t.far, 0) end,
    read = function(t) return taken(t.hv, {"ds-relay-ground-station"}), 0 end,
    check = function(t, a) out("relay draws nothing when nothing is used", a < 1e5, mw(a)) end},
  {name = "platform", set = function(t) use(t.far, 50e6) use(t.pload, 30e6) end,
    read = function(t) return taken(t.hv, {"ds-relay-ground-station"}), given(t.farpole, "ds-relay-receiver") end,
    check = function(t, a, b) out("relay also feeds its platform", near(b, 50e6) and t.pload.energy > 0 and near(a, (50e6 / 0.95 + 30e6) / 0.95, 0.02), mw(a) .. " up, " .. mw(b) .. " down") end},
  {name = "two relays", set = function(t) use(t.far, 500e6) use(t.pload, 0) t.relay2 = mk(t.ship.surface, "ds-rubidium-platform-relay", 9, 0) t.station2 = mk(t.nauvis, "ds-relay-ground-station", -30, -34) t.farrec2 = mk(t.nauvis, "ds-relay-receiver", 34, -34) end,
    read = function(t) return taken(t.hv, {"ds-relay-ground-station"}), given(t.farpole, "ds-relay-receiver") end,
    check = function(t, a, b)
      out("two relays add up", near(a, 400e6), mw(a)) out("and rubidium loses less", near(b, 180.5e6 + 200e6 * 0.98 * 0.98), mw(b))
    end},
  {name = "relay gone", set = function(t) t.ship.space_location = "vulcanus" end,
    read = function(t) return taken(t.hv, {"ds-relay-ground-station"}), given(t.farpole, "ds-relay-receiver") end,
    check = function(t, a, b)
      out("nothing passes once the platform is elsewhere", b < 1 and a < 1 and t.far.energy == 0, mw(a) .. " " .. mw(b))
      out("receiver tells why", t.farrec.custom_status.label[1] == "ds-relay.no-relay", serpent.line(t.farrec.custom_status.label))
    end},
  {name = "relay back", set = function(t) t.ship.space_location = "nauvis" end,
    read = function(t) return 0, given(t.farpole, "ds-relay-receiver") end, check = function(t, _, b) out("and passes again when it returns", b > 370e6, mw(b)) end},
  {name = "relay flying", set = function(t) t.ship.space_connection = "nauvis-vulcanus" end,
    read = function(t) return 0, given(t.farpole, "ds-relay-receiver") end,
    check = function(t, _, b) out("nothing passes in flight", b < 1 and t.ship.space_location == nil, mw(b)) out("relay tells why", t.relay.custom_status.label[1] == "ds-relay.in-flight", serpent.line(t.relay.custom_status.label)) end},

  {name = "beam", set = function(t) use(t.far, 0) t.taken = call("set_beam_target", t.a, "vulcanus") use(t.v1, 2e9) end,
    check = function(t, a, b)
      out("a target can be set", t.taken, "") out("transmitter takes 900 MW", near(a, 900e6), mw(a)) out("K is 16 GW at full load", near(b, curve(16e9, 900e6), 0.003), mw(b))
      out("transmitter says so", t.a.custom_status.label[1] == "ds-beam.sending", serpent.line(t.a.custom_status.label))
    end},
  {name = "beam half", set = function(t) use(t.v1, 400e6) end,
    check = function(t, a, b) out("K is 16 GW at part load", near(b, 400e6, 0.003) and near(a, 16e9 * 0.4e9 / (16e9 - 0.4e9), 0.003), mw(a) .. " for " .. mw(b)) end},
  {name = "beam idle", set = function(t) use(t.v1, 0) end,
    check = function(t, a) out("a beam draws nothing when nothing is used", a < 1e5, mw(a)) end},
  {name = "sum", set = function(t) use(t.v1, 5e9) t.b = mk(t.nauvis, "ds-beam-transmitter", 8, 0) call("set_beam_target", t.b, "vulcanus") end,
    check = function(t, a, b) out("two transmitters share one curve", near(a, 1800e6) and near(b, curve(16e9, 1800e6), 0.003), mw(a) .. " gives " .. mw(b)) end},
  {name = "sharing", set = function(t) use(t.v1, 2e9) t.r2 = mk(t.vulcanus, "ds-beam-receiver", 20, 0) use(t.v2, 2e9) end,
    read = function(t) return given(t.vpole, "ds-beam-receiver"), given(t.v2pole, "ds-beam-receiver") end,
    check = function(t, a, b) out("two receivers share what arrives", near(a + b, curve(16e9, 1800e6), 0.003) and near(a, b, 0.02), mw(a) .. " and " .. mw(b)) end},
  {name = "sharing unevenly", set = function(t) use(t.v2, 100e6) end,
    read = function(t) return given(t.vpole, "ds-beam-receiver"), given(t.v2pole, "ds-beam-receiver") end,
    check = function(t, a, b) out("what one does not need goes to the other", near(b, 100e6, 0.02) and near(a + b, curve(16e9, 1800e6), 0.003), mw(a) .. " and " .. mw(b)) end},
  {name = "caesium", set = function(t)
      use(t.v2, 0) use(t.v1, 5e9) call("set_beam_target", t.b, nil)
      t.a = t.nauvis.create_entity{name = "ds-caesium-beam-transmitter", position = t.a.position, force = "player", fast_replace = true, spill = false, raise_built = true}
    end,
    check = function(t, a, b)
      out("an upgraded transmitter keeps its target", call("beam_state", t.a).target == "vulcanus", serpent.line(call("beam_state", t.a)))
      out("caesium has 1.5 times the K", near(b, curve(24e9, 900e6), 0.003), mw(b))
    end},
  {name = "mixed", set = function(t) call("set_beam_target", t.b, "vulcanus") end,
    check = function(t, a, b) out("a mixed pair takes the mean factor", near(b, curve(20e9, 1800e6), 0.003), mw(b)) end},
  {name = "niobium", set = function(t) call("set_beam_target", t.a, nil) call("set_beam_target", t.b, nil) call("set_beam_target", t.nb, "vulcanus") use(t.v1, 5e9) use(t.v2, 5e9) end,
    check = function(t, a, b) out("one receiver gives at most 5 GW", near(b, 5e9, 0.003), mw(b)) end},
  {name = "niobium full", set = function(t) t.more = {} for i = 1, 3 do t.more[i] = mk(t.vulcanus, "ds-beam-receiver", 0, 10 * i) end use(t.v1, 30e9) end,
    read = function(t) return sent(), given(t.vpole, "ds-beam-receiver") + given(t.v2pole, "ds-beam-receiver") end,
    check = function(t, a, b) out("niobium takes 18 GW with 10 times the K", near(a, 18e9) and near(b, curve(160e9, 18e9), 0.003), mw(a) .. " gives " .. mw(b)) end},
  {name = "two planets", set = function(t)
      for _, r in pairs(t.more) do r.destroy() end call("set_beam_target", t.nb, nil) call("set_beam_target", t.a, "vulcanus") call("set_beam_target", t.g, "vulcanus")
      use(t.v1, 5e9) use(t.v2, 0)
    end,
    check = function(t, a, b) out("each planet has its own curve", near(b, curve(24e9, 900e6) + curve(16e9, 900e6), 0.003), mw(b)) end},
  {name = "long", set = function(t) t.taken = call("set_beam_target", t.g, "aquilo") use(t.aq, 5e9) use(t.v1, 0) end,
    read = function(t) return 0, given(t.aqpole, "ds-beam-receiver") end,
    check = function(t, _, b) out("K is 12 GW up to 30,000 km", t.taken and near(b, curve(12e9, 900e6), 0.003), mw(b)) end},
  {name = "refusals", set = function(t)
      out("Nauvis is 45,000 km from Aquilo", call("beam_distance", "nauvis", "aquilo") == 45000, call("beam_distance", "nauvis", "aquilo"))
      out("too far is refused", call("set_beam_target", t.a, "aquilo") == false, "") out("its own planet is refused", call("set_beam_target", t.a, "nauvis") == false, "")
      out("nonsense is refused", call("set_beam_target", t.a, "nowhere") == false, "")
      call("set_beam_target", t.low, "vulcanus") use(t.v1, 5e9)
      game.forces.player.technologies["ds-long-power-beam"].researched = false
    end,
    read = function(t) return t.low.energy, given(t.aqpole, "ds-beam-receiver") end,
    check = function(t, _, b)
      out("a range needs its technology", b < 1 and call("beam_state", t.g).obstacle == "not-researched", mw(b))
      out("a transmitter on high voltage is stopped", call("beam_state", t.low).sent == 0 and t.low.custom_status.label[1] == "ds-status.wrong-voltage", serpent.line(t.low.custom_status.label))
      game.forces.player.technologies["ds-long-power-beam"].researched = true
    end},
  {name = "deep space", set = function(t)
      if not t.deep then L.info("the shattered planet is no planet in this build") out("a place that is no planet is refused", call("set_beam_target", t.a, "shattered-planet") == false, "") return end
      t.taken = call("set_beam_target", t.g, "shattered-planet") use(t.dload, 5e9)
    end,
    read = function(t) return 0, t.deep and given(t.dpole, "ds-beam-receiver") or 0 end,
    check = function(t, _, b) if t.deep then out("the shattered planet needs a relay at the edge", t.taken and b < 1 and call("beam_state", t.g).obstacle == "no-relay", mw(b)) end end},
  {name = "deep space with a relay", set = function(t) if t.deep then t.ship.space_location = "solar-system-edge" end end,
    read = function(t) return 0, t.deep and given(t.dpole, "ds-beam-receiver") or 0 end,
    check = function(t, _, b) if t.deep then out("K is 8 GW to the shattered planet", near(b, curve(8e9, 900e6), 0.003), mw(b)) end end},
  {name = "legendary station", set = function(t)
      for _, key in pairs({"station", "station2", "farrec", "farrec2"}) do t[key].destroy{raise_destroy = true} end
      t.station = mk(t.nauvis, "ds-relay-ground-station", -30, -30, {quality = "legendary"}) t.farrec = mk(t.nauvis, "ds-relay-receiver", 34, -30, {quality = "legendary"})
      t.ship.space_location = "nauvis" use(t.far, 450e6)
    end,
    read = function(t) return taken(t.hv, {{name = "ds-relay-ground-station", quality = "legendary"}}), given(t.farpole, {name = "ds-relay-receiver", quality = "legendary"}) end,
    check = function(t, a) out("quality does not raise what a station takes", near(a, 200e6), mw(a)) end},
  {name = "legendary receiver", set = function(t) t.station2 = mk(t.nauvis, "ds-relay-ground-station", -30, -34, {quality = "legendary"}) end,
    read = function(t) return taken(t.hv, {{name = "ds-relay-ground-station", quality = "legendary"}}), given(t.farpole, {name = "ds-relay-receiver", quality = "legendary"}) end,
    check = function(t, a, b) out("nor what a receiver gives", near(b, 200e6), mw(a) .. " up, " .. mw(b) .. " down") end}
}
local LENGTH = 900
script.on_init(function()
  storage.t = {} local t = storage.t
  remote.call("space_finish_script", "set_no_victory", true) -- reaching the edge of the solar system would end the game
  game.forces.player.research_all_technologies()
  game.map_settings.enemy_expansion.enabled = false
  for name in pairs(game.planets) do game.forces.player.unlock_space_location(name) end
  local n = ground("nauvis", 45) t.nauvis = n
  -- Relay: a station at one end, a receiver with no line at the other
  t.hv = mk(n, "substation", -34, -30) L.src(n, -34, -26, 1e9) t.station = mk(n, "ds-relay-ground-station", -30, -30)
  t.farpole = mk(n, "ds-extra-high-substation", 31, -33) t.farrec = mk(n, "ds-relay-receiver", 34, -30) t.far = L.load(n, 31, -30, 1) t.far.energy = 0
  t.ship = L.platform("relay ship", "nauvis", 12) t.relay = mk(t.ship.surface, "ds-platform-relay", 5, 0) t.pload = L.load(t.ship.surface, -6, 0, 1)
  out("a relay stands only on a platform", not n.can_place_entity{name = "ds-platform-relay", position = {0, 30}} and not t.ship.surface.can_place_entity{name = "ds-relay-ground-station", position = {9, 6}}, "")
  -- Beams
  t.home = mk(n, "ds-superconducting-tower", 4, 0) L.src(n, 4, 2, 6e9) t.a = mk(n, "ds-beam-transmitter", 0, 0)
  t.nbpole = mk(n, "ds-niobium-tower", 4, 28) L.src(n, 6, 28, 40e9) t.nb = mk(n, "ds-niobium-beam-transmitter", 0, 28)
  mk(n, "substation", -34, 20) L.src(n, -34, 24, 2e9) t.low = mk(n, "ds-beam-transmitter", -30, 20)
  local v = ground("vulcanus", 45) t.vulcanus = v
  t.vpole = mk(v, "ds-niobium-tower", 4, 0) for i = 1, 3 do mk(v, "ds-niobium-tower", 4, i * 10) end mk(v, "ds-beam-receiver", 0, 0) t.v1 = L.load(v, 4, 2, 1)
  t.v2pole = mk(v, "ds-superconducting-tower", 24, 0) t.v2 = L.load(v, 26, 0, 1)
  local g = ground("gleba", 20) mk(g, "ds-ultra-high-substation", 4, 4) L.src(g, 4, 8, 6e9) t.g = mk(g, "ds-beam-transmitter", 0, 0)
  local a = ground("aquilo", 20) t.aqpole = mk(a, "ds-ultra-high-substation", 4, 4) mk(a, "ds-beam-receiver", 0, 0) t.aq = L.load(a, 8, 4, 1)
  if game.planets["shattered-planet"] then
    t.deep = true local d = ground("shattered-planet", 20) t.dpole = mk(d, "ds-ultra-high-substation", 4, 4) mk(d, "ds-beam-receiver", 0, 0) t.dload = L.load(d, 8, 4, 1)
  end
  t.step, t.from = 0, 60
end)
script.on_event(defines.events.on_tick, function(e)
  local t = storage.t
  local at = e.tick - t.from
  if at < 0 or not t.from then return end
  local function read() local s = steps[t.step] if s.read then return s.read(t) end return sent(), given(t.vpole, "ds-beam-receiver") end
  if at % LENGTH == 0 then
    if steps[t.step] then local a, b = read() steps[t.step].check(t, (a - t.m1) / 4, (b - t.m2) / 4) end
    t.step = t.step + 1
    if not steps[t.step] then t.from = 1e9 L.done() return end
    steps[t.step].set(t)
  elseif at % LENGTH == LENGTH - 240 then t.m1, t.m2 = read() end
end)
