-- ticks: 7100
-- Cold and heat slow machines to a quarter, speed modules cannot hide it, and cooled bays slow spoilage by their share.
local L = require("lib")
local out, mk = L.out, L.mk
local function bay_near(ps, name)
  for y = -40, 40 do for x = -40, 40 do
    if ps.can_place_entity{name = name, position = {x, y}, force = "player", build_check_type = defines.build_check_type.manual} then
      local e = ps.create_entity{name = name, position = {x, y}, force = "player", raise_built = true}
      if e then return e end
    end
  end end
end
script.on_init(function()
  storage.t = {} local t = storage.t
  game.forces.player.research_all_technologies() game.forces.player.unlock_space_platforms()
  t.pl = {}
  for _, loc in pairs{"nauvis", "aquilo", "vulcanus"} do
    local p = L.platform(loc, loc, 20) local s = p.surface local q = {p = p, m = {}}
    L.src(s, -17, -17) L.src(s, -17, -14)
    for i, mods in pairs{0, 4} do
      local m = mk(s, "assembling-machine-3", -15.5 + i * 5, 14.5) L.craft(m, "iron-gear-wheel", 200) if mods > 0 then m.get_module_inventory().insert{name = "speed-module-3", count = mods} end q.m[i] = m
    end
    q.pack = mk(s, "electric-furnace", 5.5, 14.5) q.pack.insert{name = "iron-plate", count = 1} 
    t.pl[loc] = q
  end
  -- spoilage: no bays, one plain and one cooled bay, two cooled bays
  t.hub = {}
  for i, bays in pairs{{}, {"cargo-bay", "ds-cooled-cargo-bay"}, {"ds-cooled-cargo-bay", "ds-cooled-cargo-bay"}, {"ds-cooled-cargo-bay"}} do
    local p = L.platform("bay" .. i, "nauvis", 14) if i < 4 then L.src(p.surface, 12, 12) end
    p.hub.insert{name = "yumako", count = 50}
    local placed = 0 for _, name in pairs(bays) do if bay_near(p.surface, name) then placed = placed + 1 end end
    t.hub[i] = {p = p, want = #bays, placed = placed}
  end
end)
script.on_event(defines.events.on_tick, function(e)
  local t, k = storage.t, e.tick
  if k % 60 == 0 then for _, q in pairs(t.pl) do for _, m in pairs(q.m) do m.insert{name = "iron-plate", count = 400} m.get_output_inventory().clear() end end end
  if k == 3000 then for _, q in pairs(t.pl) do for i, m in pairs(q.m) do q["a" .. i] = m.products_finished end end end
  if k == 6000 then
    for i, h in pairs(t.hub) do local inv = h.p.hub.get_inventory(defines.inventory.hub_main) for n = 1, #inv do if inv[n].valid_for_read and inv[n].name == "yumako" then h.spoil = inv[n].spoil_percent end end end
    for i, want in pairs{[2] = 0.75, [3] = 0.5, [4] = 1} do local h = t.hub[i] local r = h.spoil / t.hub[1].spoil
      out("bays placed " .. i, h.placed == h.want, h.placed) out("platform spoilage ratio " .. want, math.abs(r - want) < 0.04, string.format("%.3f", r)) end
  end
  if k == 7000 then
    local base = t.pl.nauvis for i = 1, 2 do base["r" .. i] = base.m[i].products_finished - base["a" .. i] end
    for _, loc in pairs{"aquilo", "vulcanus"} do local q = t.pl[loc] for i = 1, 2 do
      local r = (q.m[i].products_finished - q["a" .. i]) / base["r" .. i]
      out(loc .. (i == 1 and " plain" or " with speed modules") .. " runs at a quarter", math.abs(r - 0.25) < 0.04, string.format("%.3f", r)) end end
    L.done()
  end
end)
