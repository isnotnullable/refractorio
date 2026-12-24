-- ticks: 36100
-- Can a freezing platform keep up with its own ammunition? Yellow magazines from asteroid iron, at Aquilo, with no heating at all.
local L = require("lib")
local mk, out = L.mk, L.out
script.on_init(function()
  storage.t = {} local t = storage.t
  game.forces.player.research_all_technologies() game.forces.player.unlock_space_platforms()
  t.pl = {}
  for _, loc in pairs{"nauvis", "aquilo"} do
    local s = L.platform(loc, loc, 20).surface L.src(s, -17, -17)
    local q = {crush = mk(s, "crusher", -10, 12), smelt = mk(s, "electric-furnace", -4.5, 12.5), make = mk(s, "assembling-machine-3", 1.5, 12.5)}
    for _, e in pairs(s.find_entities()) do e.destructible = false end -- asteroids are not part of this test
    q.crush.set_recipe("metallic-asteroid-crushing") q.make.set_recipe("firearm-magazine") t.pl[loc] = q
  end
end)
script.on_nth_tick(30, function(e)
  local t = storage.t
  for _, q in pairs(t.pl) do
    q.crush.insert{name = "metallic-asteroid-chunk", count = 5} q.smelt.insert{name = "iron-ore", count = 50} q.make.insert{name = "iron-plate", count = 50}
    for _, m in pairs(q) do if type(m) == "userdata" then m.get_output_inventory().clear() end end
  end
  if e.tick == 3600 or e.tick == 36000 then
    for loc, q in pairs(t.pl) do for _, n in pairs{"crush", "smelt", "make"} do local key = n .. "0" if e.tick == 3600 then q[key] = q[n].products_finished else q[n .. "r"] = (q[n].products_finished - q[key]) / 9 end end end
  end
  if e.tick == 36000 then
    for _, loc in pairs{"nauvis", "aquilo"} do local q = t.pl[loc] L.info(string.format("%s per minute: crushes %.1f, smelts %.1f, magazines %.1f", loc, q.crushr, q.smeltr, q.maker)) end
    local q = t.pl.aquilo
    local iron = math.min(q.crushr * 20, q.smeltr) -- plates a minute from one crusher and one furnace
    out("one unheated line still arms a platform", math.min(iron / 4, q.maker) >= 2, string.format("%.1f magazines a minute", math.min(iron / 4, q.maker)))
    out("cold costs three quarters of the output", math.abs(q.maker / t.pl.nauvis.maker - 0.25) < 0.03, string.format("%.3f", q.maker / t.pl.nauvis.maker))
    L.done()
  end
end)
