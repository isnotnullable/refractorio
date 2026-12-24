-- ticks: 3000
-- How many deep deposits a prospector radar finds, and where. Surveys whole radar areas at once.
local L = require("lib")
local R = 24
script.on_init(function()
  storage.t = {n = 0}
  game.forces.player.research_all_technologies()
end)
local spots = {{0, 0}, {60, 0}, {-60, 30}, {0, 90}, {-20, -70}, {120, 60}}
script.on_event(defines.events.on_tick, function(e)
  local t, k = storage.t, e.tick
  local s = game.surfaces.nauvis
  if k == 10 then for _, o in pairs(spots) do for x = -R, R do for y = -R, R do remote.call("refractorio", "deep_only", s.index, "player", o[1] + x, o[2] + y) end end end end
  if k == 2900 then
    local all, counts, total, nearest = s.find_entities_filtered{type = "resource"}, {}, 0, 1e9
    local found = remote.call("refractorio", "deep_list")
    for i, o in pairs(spots) do counts[i] = 0
      for _, d in pairs(found) do if math.abs(d.x / 32 - o[1]) <= R + .5 and math.abs(d.y / 32 - o[2]) <= R + .5 then counts[i] = counts[i] + 1 end end total = total + counts[i] end
    local ore = 0 for _, r in pairs(all) do if r.name:find("^ds%-deep") then ore = ore + r.amount nearest = math.min(nearest, math.sqrt(r.position.x ^ 2 + r.position.y ^ 2)) end end
    L.info("per radar " .. table.concat(counts, " ") .. string.format(" mean %.2f, %d deposits, %.1fM ore each, nearest tile %.0f", total / #spots, #found, ore / 1e6 / math.max(1, #found), nearest))
    L.out("none close to the start", nearest > 370, string.format("%.0f tiles", nearest))
    L.done()
  end
end)
