-- ticks: 10600
-- Limits per line, overloads, ghosts and recovery.
local L = require("lib")
local out, mk = L.out, L.mk
local function alive(list) local n = 0 for _, p in pairs(list) do if p.valid then n = n + 1 end end return n end
local function ghosts(s, name, y) return s.count_entities_filtered{name = "entity-ghost", ghost_name = name, area = {{-300, y - 9}, {300, y + 9}}} end
local function grid(s, y, pole, count, gap, supply, use)
  local g = {y = y, pole = pole, poles = {}}
  for i = 0, count - 1 do g.poles[#g.poles + 1] = mk(s, pole, -220 + i * gap, y) end
  -- supply and load stand at the first pole, so losing poles further out changes nothing in the load
  g.src = L.src(s, -220, y - 2, supply) g.load = L.load(s, -220, y + 2, use)
  return g
end
script.on_init(function()
  storage.t = {} local t = storage.t
  game.forces.player.research_all_technologies()
  local s = L.lab() t.s = s
  t.mv_ok = grid(s, -180, "medium-electric-pole", 40, 8, 2e9, 45e6)     -- under 50 MW
  t.mv_20 = grid(s, -150, "medium-electric-pole", 40, 8, 2e9, 60e6)     -- 20% over: 10% of 40 = 4
  -- far over: 15% of 40 = 6. A block of poles, so that the load stays connected whichever ones burn.
  t.mv_max = {y = -115, pole = "medium-electric-pole", poles = {}}
  for x = 0, 7 do for y = 0, 4 do t.mv_max.poles[#t.mv_max.poles + 1] = mk(s, "medium-electric-pole", -220 + x * 3, -121 + y * 3) end end
  L.src(s, -211.5, -116.5, 2e9) t.mv_max.load = L.load(s, -205.5, -116.5, 200e6)
  t.hv_ok = grid(s, -90, "ds-high-voltage-tower", 14, 30, 2e9, 190e6)   -- under 200 MW
  t.hv_over = grid(s, -52, "ds-high-voltage-tower", 14, 30, 2e9, 300e6) -- 50% over: 15% of 14 = 2
  t.big = grid(s, -16, "big-electric-pole", 14, 30, 2e9, 45e6)
  t.lv = grid(s, 14, "small-electric-pole", 40, 6, 2e9, 11e6)            -- 10% over: 5% of 40 = 2
  -- high voltage tower next to a big pole must not join
  t.a, t.b = mk(s, "big-electric-pole", 0, 60), mk(s, "ds-high-voltage-tower", 10, 60)
  L.wire(t.a, L.C.pole_copper, t.b, L.C.pole_copper)
  t.c, t.d = mk(s, "substation", 40, 60), mk(s, "ds-high-voltage-tower", 50, 60)
  -- a big medium line behind one transformer: the transformer is the limit
  t.p1, t.p2 = mk(s, "medium-electric-pole", 0, 100), mk(s, "ds-high-voltage-tower", 12, 100)
  L.src(s, 0, 98) t.x = mk(s, "ds-transformer-hv", 6, 100)
  L.wire(t.x, L.C.power_switch_left_copper, t.p1, L.C.pole_copper) L.wire(t.x, L.C.power_switch_right_copper, t.p2, L.C.pole_copper)
  t.xl = L.load(s, 12, 102, 150e6) t.xl.energy = 0
  -- upgrading a line in place
  t.u = {} for i = 0, 3 do t.u[i] = mk(s, "big-electric-pole", i * 25, 140) end
end)
script.on_event(defines.events.on_tick, function(e)
  local t, k = storage.t, e.tick
  if k == 1200 then
    for _, name in pairs{"lv", "hv_ok", "hv_over", "big"} do local st = t[name].poles[1].electric_network.parent_network.statistics local w = 0 for n in pairs(st.output_counts) do w = w + st.get_flow_count{name = n, category = "output", precision_index = defines.flow_precision_index.five_seconds} * 60 end L.info(name .. " load " .. w / 1e6) end
    for _, name in pairs{"mv_ok", "mv_20", "mv_max", "hv_ok", "hv_over", "big", "lv"} do out(name .. " no loss during the warning", alive(t[name].poles) == #t[name].poles, alive(t[name].poles)) end
    out("big pole and tower do not join", t.a.electric_network.id ~= t.b.electric_network.id, "")
    out("substation and tower join", t.c.electric_network.id == t.d.electric_network.id, "")
    local flow = t.p2.electric_network.parent_network.statistics
    local w = 0 for n in pairs(flow.output_counts) do w = w + flow.get_flow_count{name = n, category = "output", precision_index = defines.flow_precision_index.five_seconds} * 60 end
    out("large transformer carries about 100 MW", w > 85e6 and w < 105e6, string.format("%.1f MW", w / 1e6))
    for i = 0, 3 do t.u[i] = t.s.create_entity{name = "ds-high-voltage-tower", position = t.u[i].position, force = "player", fast_replace = true, spill = false, raise_built = true} end
    out("a line upgraded in place stays joined", t.u[0].electric_network.id == t.u[3].electric_network.id, "")
  end
  if k == 4500 then
    local want = {mv_ok = 0, mv_20 = 4, mv_max = 6, hv_ok = 0, hv_over = 2, big = 0, lv = 2}
    for name, n in pairs(want) do local g = t[name] local lost = #g.poles - alive(g.poles)
      out(name .. " loses " .. n, lost == n, lost .. " lost, " .. ghosts(t.s, g.pole, g.y) .. " ghosts") out(name .. " leaves ghosts", ghosts(t.s, g.pole, g.y) == n, "") end
    -- Still overloaded where the load survived: rebuild by hand and see that it does not burn again.
    for _, name in pairs{"mv_20", "mv_max"} do local g = t[name]
      for _, ghost in pairs(t.s.find_entities_filtered{name = "entity-ghost", area = {{-300, g.y - 9}, {300, g.y + 9}}}) do ghost.revive{raise_revive = true} end
      g.poles = t.s.find_entities_filtered{name = g.pole, area = {{-300, g.y - 9}, {300, g.y + 9}}} out(name .. " can be rebuilt", #g.poles == 40, #g.poles) end
    out("a rebuilt line is whole again", (function() local id = t.mv_20.poles[1].electric_network.id for _, p in pairs(t.mv_20.poles) do if p.electric_network.id ~= id then return false end end return true end)(), "")
  end
  if k == 6600 then
    out("no second burn while still overloaded", alive(t.mv_max.poles) == 40, alive(t.mv_max.poles))
    t.mv_20.load.power_usage = 20e6 / 60 -- the load drops
  end
  if k == 7500 then t.mv_20.load.power_usage = 60e6 / 60 end -- and rises again
  if k == 10500 then
    out("burns again after the load has dropped and risen", alive(t.mv_20.poles) < 40, alive(t.mv_20.poles))
    out("still resting without a drop", alive(t.mv_max.poles) == 40, alive(t.mv_max.poles))
    L.done()
  end
end)
