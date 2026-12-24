-- ticks: 18100
-- Thrusters in flight, and radiators near Vulcanus.
local L = require("lib")
local out, mk = L.out, L.mk
local names = {"thruster", "ds-thruster-2", "ds-thruster-3", "ds-thruster-4"}
local function near(name, value, wanted, tolerance, extra)
  out(name, value ~= nil and math.abs(value - wanted) <= wanted * (tolerance or 0.02), string.format("%.4g, wanted %.4g %s", value or -1, wanted, extra or ""))
end

-- A platform 42 wide with thrusters along its lower edge, on its way to Vulcanus.
local function ship(tier, count, half)
  local p = L.platform("ship " .. tier .. " x" .. count .. (half and " small" or ""), "nauvis", half or 20)
  local engines, w = {}, half or 20
  for i = 1, count do engines[i] = mk(p.surface, names[tier], -w + 2 + (i - 1) * 4, w + 3.5) end
  p.schedule = {current = 1, records = {{station = "vulcanus"}}}
  p.paused = false
  return {p = p, engines = engines, tier = tier, count = count, burnt = 0}
end

script.on_init(function()
  storage.t = {} local t = storage.t
  local force = game.forces.player
  force.unlock_space_platforms() force.unlock_space_location("vulcanus")
  -- Three thrusters of a tier push as hard as two of the next one. Tier 2 is the thruster of 0.1.
  t.ships = {}
  for _, spec in pairs({{1, 6}, {2, 4}, {2, 6}, {3, 4}, {3, 6}, {4, 4}}) do t.ships[spec[1] .. "x" .. spec[2]] = ship(spec[1], spec[2]) end
  t.first = ship(1, 2, 9) -- a small first ship
  t.former = ship(2, 2, 9)
  t.hot = {}
  for key, spec in pairs({[1] = {"ds-radiator", "normal"}, [2] = {"ds-radiator-2", "normal"}, [3] = {"ds-radiator-3", "normal"}, [4] = {"ds-radiator", "rare"}}) do
    local p = L.platform("hot" .. key, "vulcanus", 20)
    for i = 0, 2 do mk(p.surface, spec[1], -10.5 + i * 4, 14.5, {quality = spec[2]}) end
    t.hot[key] = {p = p, tiles = p.surface.count_tiles_filtered{name = "space-platform-foundation"}, covers = 3 * ({150, 225, 340, 240})[key], name = spec[2] .. " " .. spec[1]}
  end
end)

local function all_ships(t) local list = {t.first, t.former} for _, q in pairs(t.ships) do list[#list + 1] = q end return list end
script.on_nth_tick(10, function(e)
  local t = storage.t
  for _, q in pairs(all_ships(t)) do
    if q.p.valid and q.p.surface then
      for _, engine in pairs(q.engines) do
        for i, fluid in pairs({"thruster-fuel", "thruster-oxidizer"}) do
          engine.set_fluid(i, {name = fluid, amount = 1000})
        end
      end
      for _, a in pairs(q.p.surface.find_entities_filtered{type = "asteroid"}) do a.destroy() end
    end
  end
end)
script.on_event(defines.events.on_tick, function(e)
  local t, k = storage.t, e.tick
  if k % 10 == 9 and k > 1200 and k < 2400 then
    -- What nine ticks burnt out of full tanks
    for _, q in pairs(all_ships(t)) do q.burnt = q.burnt + 1000 - q.engines[1].get_fluid(1).amount q.samples = (q.samples or 0) + 1 end
  end
  if k == 2400 then
    for key, q in pairs(t.ships) do q.speed = q.p.speed L.info(string.format("ship %s: %.4f tiles a tick, one thruster burns %.2f fuel a tick, weight %.0f t", key, q.speed, q.burnt / q.samples / 9, q.p.weight / 1e6)) end
    local s = t.ships
    near("six of tier 1 fly like four of tier 2", s["1x6"].speed / s["2x4"].speed, 1, 0.01) near("six of tier 2 like four of tier 3", s["2x6"].speed / s["3x4"].speed, 1, 0.01)
    near("six of tier 3 like four of tier 4", s["3x6"].speed / s["4x4"].speed, 1, 0.01)
    out("a higher tier flies faster", s["1x6"].speed < s["2x6"].speed and s["2x6"].speed < s["3x6"].speed, "")
    for key, q in pairs(s) do near("fuel use of ship " .. key .. " for each thruster", q.burnt, s["2x4"].burnt, 0.01) end
    L.info(string.format("small ship: tier 1 %.1f km/s, tier 2 %.1f km/s", t.first.p.speed * 60, t.former.p.speed * 60))
  end
  for _, q in pairs({t.first, t.former}) do if not q.there and k > 100 and q.p.space_location and q.p.space_location.name == "vulcanus" then q.there = k end end
  if k == 18000 then
    out("a small first ship with two tier 1 thrusters reaches Vulcanus", t.first.there ~= nil, string.format("%.1f minutes, %.1f with the old thruster", (t.first.there or 0) / 3600, (t.former.there or 0) / 3600))
    for _, h in ipairs(t.hot) do
      -- Without radiators a platform here ends at 140 degrees or so, with enough of them at 40.
      local bare = 1 - math.min(1, h.covers / h.tiles)
      h.now = remote.call("refractorio", "platform_temperature", h.p.index) h.bare = bare
      L.info(string.format("%s: %d tiles, %.0f covered, %.1f degrees", h.name, h.tiles, h.covers, h.now))
    end
    local excess = (t.hot[1].now - 40) / t.hot[1].bare
    for i = 2, 4 do near(t.hot[i].name .. " cools by what it covers", t.hot[i].now, 40 + excess * t.hot[i].bare, 0.02) end
    out("no radiator would be hotter", excess > 90, excess)
    L.done()
  end
end)
