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
  local sum = {} for _, e in pairs(v.find_entities_filtered{name = {"ds-mineral-sand", "ds-chromite"}}) do sum[e.name] = (sum[e.name] or 0) + e.amount end L.info(serpent.line(sum))
  L.done()
end)
