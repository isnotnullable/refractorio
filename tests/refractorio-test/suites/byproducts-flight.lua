-- ticks: 1900
-- Ion thrusters: how fast nine of them push a platform, and how much xenon they take, beside nine ordinary thrusters.
local L = require("lib")
local out, mk = L.out, L.mk
local function ship(name, thruster)
  local p = L.platform(name, "nauvis", 20)
  p.space_connection = "nauvis-vulcanus" p.distance = 0.1
  p.schedule = {current = 1, records = {{station = "vulcanus"}}}
  local q = {p = p, t = {}, thruster = thruster}
  for x = -16, 16, 4 do q.t[#q.t + 1] = p.surface.create_entity{name = thruster, position = {x, 23.5}, force = "player"} end
  p.paused = false
  return q
end
script.on_init(function()
  game.forces.player.research_all_technologies() game.forces.player.unlock_space_platforms()
  for _, place in pairs{"vulcanus"} do game.forces.player.unlock_space_location(place) end
  storage.t = {vanilla = ship("vanilla", "thruster"), ion = ship("ion", "ds-ion-thruster"), half = ship("half", "ds-ion-thruster")}
  -- A pipe round the far end joins the two lines of the row.
  local s, floor = storage.t.half.p.surface, {} for y = 21, 23 do floor[#floor + 1] = {name = "space-platform-foundation", position = {18, y}} end s.set_tiles(floor)
  for y = 21.5, 23.5 do mk(s, "pipe", 18.5, y) end
end)
local function fill(m, fluids) for box, name in pairs(fluids) do m.set_fluid(box, {name = name, amount = name == "ds-xenon" and 20 or 1000}) end end
local function held(q) local sum = 0 for _, m in pairs(q.t) do for box = 1, 2 do local f = m.get_fluid(box) sum = sum + (f and f.amount or 0) end end return sum end
script.on_event(defines.events.on_tick, function(e)
  local t, k = storage.t, e.tick
  if k % 10 == 0 then
    for _, q in pairs{t.vanilla, t.ion, t.half} do for _, a in pairs(q.p.surface.find_entities_filtered{type = "asteroid"}) do a.destroy() end end
    for _, m in pairs(t.vanilla.t) do fill(m, {"thruster-fuel", "thruster-oxidizer"}) end
    if t.last then t.used = (t.used or 0) + t.last - held(t.ion) end
    for _, m in pairs(t.ion.t) do fill(m, {"ds-xenon", "ds-xenon"}) end
    t.last = held(t.ion)
    if k == 1500 then t.start, t.used = t.ion.p.distance, 0 end
  end
  -- One box of the first thruster only: the row has to pass the xenon on.
  if k % 60 == 0 and k < 1200 then t.half.t[1].set_fluid(1, {name = "ds-xenon", amount = 20}) end
  if k == 1500 then
    local starved = 0 for _, m in pairs(t.half.t) do for box = 1, 2 do local f = m.get_fluid(box) if not f or f.amount < 5 then starved = starved + 1 end end end
    out("one line feeds the whole row, with a pipe round its end", starved == 0 and t.half.p.speed > 1, string.format("%d of 18 boxes starved, %.0f km/s", starved, t.half.p.speed * 60))
  end
  if k == 1800 then
    local ion, vanilla = t.ion.p.speed * 60, t.vanilla.p.speed * 60
    local rate = t.used / 9 / 5
    L.info(string.format("nine thrusters each on a platform of 41 by 41: ion %.0f km/s, ordinary %.0f km/s, xenon %.3f a second for each ion thruster", ion, vanilla, rate))
    out("an ion thruster is weak", ion > 80 and ion < vanilla * 0.75, string.format("%.0f of %.0f km/s", ion, vanilla))
    out("an ion thruster needs 0.15 xenon a second", math.abs(rate - 0.15) < 0.01, string.format("%.3f", rate))
    out("ions go forward by themselves", t.ion.p.distance > t.start, string.format("%.3f to %.3f", t.start, t.ion.p.distance))
    L.done()
  end
end)
