-- ticks: 60
-- The new ores on fresh maps, and the pumpjack and drills on them.
local L = require("lib")
local out = L.out
local function count(s, name) return s.count_entities_filtered{type = "resource", name = name} end
script.on_init(function()
  local n = game.surfaces.nauvis n.request_to_generate_chunks({0, 0}, 22) n.force_generate_chunk_requests()
  local v = game.planets.vulcanus.create_surface() v.request_to_generate_chunks({0, 0}, 16) v.force_generate_chunk_requests()
  for _, name in pairs{"ds-cassiterite", "ds-brine"} do out(name .. " on Nauvis", count(n, name) > 0, count(n, name)) out("no " .. name .. " on Vulcanus", count(v, name) == 0, "") end
  for _, name in pairs{"ds-mineral-sand", "ds-chromite"} do out(name .. " on Vulcanus", count(v, name) > 0, count(v, name)) out("no " .. name .. " on Nauvis", count(n, name) == 0, "") end
  for _, name in pairs{"tungsten-ore", "calcite", "coal"} do L.info("vulcanus " .. name .. " " .. count(v, name)) end
  for _, name in pairs{"ds-magnetite", "ds-galena", "ds-bauxite", "crude-oil"} do L.info("nauvis " .. name .. " " .. count(n, name)) end
  for _, name in pairs{"ds-columbite", "ds-zircon", "ds-thorite", "ds-plutonium-ore"} do out("no " .. name .. " on a planet", count(n, name) + count(v, name) == 0, "") end
  -- Each ore keeps to its ground, and lies within reach.
  for name, spec in pairs{["ds-hematite"] = {"moisture", 0.5, true}, ["ds-bauxite"] = {"moisture", 0.5, true}, ["ds-brine"] = {"moisture", 0.5, true}, ["ds-galena"] = {"elevation", 25, false}, ["ds-cassiterite"] = {"elevation", 25, false}} do
    local places, nearest = {}, 1e9
    for _, e in pairs(n.find_entities_filtered{name = name}) do places[#places + 1] = e.position nearest = math.min(nearest, math.sqrt(e.position.x ^ 2 + e.position.y ^ 2)) end
    local values, right = n.calculate_tile_properties({spec[1]}, places)[spec[1]], 0
    for _, value in pairs(values) do if (value < spec[2]) == spec[3] then right = right + 1 end end
    out(name .. " keeps to its ground", right / #places > 0.7, string.format("%.0f%%", 100 * right / #places))
    out(name .. " lies within 700 tiles", nearest < 700, string.format("%.0f", nearest))
  end
  local sum = {} for _, e in pairs(v.find_entities_filtered{name = {"ds-mineral-sand", "ds-chromite"}}) do sum[e.name] = (sum[e.name] or 0) + e.amount end L.info(serpent.line(sum))
  L.done()
end)
