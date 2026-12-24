-- ticks: 432100
-- Two hours of a copper line, from ore to plates, with and without outlets for its byproducts.
local L = require("lib")
local mk, out = L.mk, L.out
local N, E, S, W = defines.direction.north, defines.direction.east, defines.direction.south, defines.direction.west
local function ins(s, x, y, dir, filter)
  local i = mk(s, "bulk-inserter", x, y, {direction = dir}) i.inserter_stack_size_override = 12
  if filter then i.use_filters = true i.set_filter(1, filter) i.inserter_filter_mode = "whitelist" end return i
end
-- One row: ore chest > crusher > centrifuge > output chest. Inserters pick up on the side they face.
local function line(s, y, outlets)
  local r = {}
  r.ore = mk(s, "infinity-chest", 0.5, y + .5) r.ore.set_infinity_container_filter(1, {name = "ds-chalcopyrite", count = 500, index = 1})
  ins(s, 1.5, y + .5, W) r.crush = mk(s, "ds-jaw-crusher", 3.5, y + .5) r.crush.set_recipe("ds-crush-chalcopyrite")
  ins(s, 5.5, y + .5, W, "ds-crushed-chalcopyrite") r.spin = mk(s, "ds-ore-centrifuge", 7.5, y + .5) r.spin.set_recipe("ds-centrifuge-chalcopyrite")
  ins(s, 9.5, y + .5, W, "copper-ore") r.furnace = mk(s, "electric-furnace", 11.5, y + .5) ins(s, 13.5, y + .5, W) r.plates = mk(s, "steel-chest", 14.5, y + .5)
  -- crushing leaves stone
  ins(s, 3.5, y - 1.5, S, "stone") r.stone = mk(s, outlets and "infinity-chest" or "steel-chest", 3.5, y - 2.5)
  if outlets then
    r.stone.remove_unfiltered_items = true
    ins(s, 7.5, y + 2.5, N, "sulfur") r.dump = mk(s, "ds-jaw-crusher", 7.5, y + 4.5) r.dump.set_recipe("ds-dump-sulfur")
    ins(s, 7.5, y - 1.5, S, "ds-gold") r.gold = mk(s, "steel-chest", 7.5, y - 2.5)
    for x, item in pairs{[6.5] = "ds-anode-slime", [8.5] = "ds-residue"} do
      ins(s, x, y - 1.5, S, item) local sink = mk(s, "infinity-chest", x, y - 2.5) sink.remove_unfiltered_items = true
    end
  end
  return r
end
script.on_init(function()
  storage.t = {made = {}} local t = storage.t
  game.forces.player.research_all_technologies()
  local s = L.lab(300) t.s = s
  for i, y in pairs{0, 30} do L.src(s, -10, y - 8) for x = -8, 28, 12 do mk(s, "substation", x, y - 8) end for x = -8, 28, 12 do mk(s, "substation", x, y + 9) end t[i] = line(s, y, i == 1) end
end)
script.on_nth_tick(3600, function(e)
  local t, m = storage.t, e.tick / 3600 if m == 0 then return end
  for i = 1, 2 do local inv = t[i].plates.get_inventory(1) t.made[i] = (t.made[i] or 0) + inv.get_item_count("copper-plate") inv.clear() end
  if t[1].gold then local inv = t[1].gold.get_inventory(1) t.gold = (t.gold or 0) + inv.get_item_count("ds-gold") inv.clear() end
  if m == 60 then t.half = t.made[1] end
  if m % 30 == 0 then L.info(string.format("%d min: with outlets %d plates, %d gold; without outlets %d plates (%s)", m, t.made[1], t.gold, t.made[2], L.SN[t[2].spin.status])) end
  if m == 120 then
    out("second hour as good as the first", math.abs((t.made[1] - t.half) / t.half - 1) < 0.03, t.half .. " then " .. (t.made[1] - t.half))
    out("a processing unit's copper brings its gold", t.made[1] / t.gold < 40, string.format("%.1f plates per gold", t.made[1] / t.gold))
    out("sulfur was dumped", t[1].dump.products_finished > 0, t[1].dump.products_finished)
    out("without outlets the line stops", t.made[2] < t.made[1] / 2, t.made[2])
    L.done()
  end
end)
