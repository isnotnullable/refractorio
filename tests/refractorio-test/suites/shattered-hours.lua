-- ticks: 324100
-- An hour and a half on the shattered planet with a small base: nothing falls in the first, and the half hour after it has the promised pace.
local L = require("lib")
local out = L.out
local function state() return remote.call("refractorio", "shattered_state") end
script.on_init(function()
  local s = game.planets["shattered-planet"].create_surface()
  s.request_to_generate_chunks({0, 0}, 8) s.force_generate_chunk_requests()
  storage.s = s
  for x = -20, 20, 8 do for y = -20, 20, 8 do L.mk(s, "stone-wall", x + .5, y + .5) end end
  remote.call("refractorio", "shattered_landed_since", 0)
end)
script.on_nth_tick(60 * 60, function(e)
  if e.tick == 59 * 60 * 60 then out("59 minutes without debris", state().strikes == 0, state().strikes) end
  if e.tick == 90 * 60 * 60 then
    out("about fifteen rocks in the half hour after the first", state().strikes >= 8 and state().strikes <= 24, state().strikes .. ", " .. storage.s.count_entities_filtered{name = "stone-wall"} .. " of 36 walls left")
    out("nothing is left lying in the air", storage.s.count_entities_filtered{type = "projectile"} <= 1, "")
    L.done()
  end
end)
