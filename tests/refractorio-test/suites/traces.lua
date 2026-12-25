-- ticks: 9700
-- Rare elements that turn up by chance: how often, how many kinds, and what one does to a line that is not ready for it.
local L = require("lib")
local out, mk = L.out, L.mk
local shared = require("__refractorio__/shared")
local W, E, S = defines.direction.west, defines.direction.east, defines.direction.south
local ORES = {"ds-centrifuge-magnetite", "ds-centrifuge-hematite", "ds-centrifuge-chalcopyrite", "ds-centrifuge-galena", "ds-centrifuge-bauxite", "ds-centrifuge-cassiterite", "ds-platinum-from-ore", "ds-zinc-by-strontium"}
local is_trace, kinds = {}, 0
for _, list in pairs{shared.traces, shared.rare_traces} do for _, name in pairs(list) do is_trace[name] = true kinds = kinds + 1 end end
local MACHINES, RESIDUE = 200, 40
local END = 9600

local function ins(s, x, y, dir, filter)
  local i = mk(s, "fast-inserter", x, y, {direction = dir})
  if filter then i.use_filters = true i.set_filter(1, filter) i.inserter_filter_mode = "whitelist" end
  return i
end
-- Centrifuge > belt > furnace > chest. The sorted line has a filter inserter for the trace before the furnace.
local function line(s, y, sorted)
  local r = {}
  r.ore = mk(s, "infinity-chest", -5.5, y + .5) r.ore.set_infinity_container_filter(1, {name = "ds-crushed-hematite", count = 200, index = 1})
  ins(s, -4.5, y + .5, W) r.spin = mk(s, "ds-ore-centrifuge", -2.5, y + .5) r.spin.set_recipe("ds-centrifuge-hematite")
  ins(s, -0.5, y + .5, W)
  for x = 0, 9 do mk(s, "transport-belt", x + .5, y + .5, {direction = E}) end
  -- Slag has an outlet in both lines; only the trace has not.
  local slag = mk(s, "infinity-chest", 2.5, y - 1.5) slag.remove_unfiltered_items = true ins(s, 2.5, y - .5, S, "ds-iron-slag")
  if sorted then r.box = mk(s, "steel-chest", 4.5, y - 1.5) ins(s, 4.5, y - .5, S, "ds-titanium") end
  mk(s, "bulk-inserter", 10.5, y + .5, {direction = W}) r.furnace = mk(s, "electric-furnace", 12.5, y + .5)
  ins(s, 14.5, y + .5, W) r.plates = mk(s, "steel-chest", 15.5, y + .5)
  return r
end

script.on_init(function()
  local force = game.forces.player
  local ore, unready = force.technologies["ds-ore-centrifuging"], {}
  ore.research_recursive()
  for name in pairs(is_trace) do
    local recipe = force.recipes["ds-dump-" .. name:gsub("^ds%-", "")]
    if not name:find("barrel") and not (recipe and recipe.enabled) then unready[#unready + 1] = name end
  end
  out("whoever can centrifuge ore can dump every solid trace", #unready == 0, serpent.line(unready))
  out("residue waits for its technology", not force.recipes["ds-trace"].enabled, "")
  force.research_all_technologies()
  out("then it opens", force.recipes["ds-trace"].enabled and force.recipes["ds-trace"].prototype.allowed_effects ~= nil, "")
  unready = {}
  for _, gas in pairs{"ds-helium", "ds-nitrogen", "fluorine"} do
    if not (force.recipes["empty-" .. gas .. "-barrel"].enabled and force.recipes["ds-vent-" .. gas:gsub("^ds%-", "")].enabled) then unready[#unready + 1] = gas end
  end
  out("every gas can leave its barrel and be vented", #unready == 0, serpent.line(unready))
  local fill = force.recipes["fluorine-barrel"]
  out("fluorine cannot be put in barrels", not fill.enabled and fill.hidden, "")

  for _, name in pairs(ORES) do
    local sum, count, residue, gap, spare, last = 0, 0, false, false, false, 0
    for _, product in ipairs(prototypes.recipe[name].products) do
      if product.name == "ds-residue" then residue = true end
      if is_trace[product.name] and product.shared_probability and product.shared_probability.max < 0.01 then -- platinum ore gives platinum anyway
        local range = product.shared_probability
        if math.abs(range.min - last) > 1e-12 then gap = true end
        if product.ignored_by_productivity ~= 1 then spare = true end
        last, sum, count = range.max, sum + range.max - range.min, count + 1
      end
    end
    out(name .. " gives one of 19 traces, one time in 909", count == 19 and kinds == 19 and not residue and not gap and not spare and math.abs(sum - 0.0011) < 1e-9, string.format("%d kinds, %.6f", count, sum))
  end

  local s = L.lab(400)
  storage.lines = {line(s, 0, false), line(s, 10, true)}
  for _, y in pairs{0, 10} do for _, x in pairs{-3, 6, 14} do mk(s, "substation", x, y + 4) end end
  L.src(s, 20, 8)
  storage.t = {ore = {}, residue = {}, crafts = 0, found = {}, double = 0}
  for i = 1, MACHINES + RESIDUE do
    local x, y = (i % 20) * 4 - 40, math.floor(i / 20) * 4 + 40
    local m = mk(s, "ds-ore-centrifuge", x + .5, y + .5)
    if i <= MACHINES then m.set_recipe("ds-centrifuge-hematite") table.insert(storage.t.ore, m) else m.set_recipe("ds-trace") table.insert(storage.t.residue, m) end
    if i % 4 == 0 and math.floor(i / 20) % 4 == 0 then mk(s, "substation", x + 3, y + 7) end
  end
  for x = -38, 42, 16 do for y = 38, 94, 14 do if s.can_place_entity{name = "substation", position = {x, y}} then mk(s, "substation", x, y) end end end
end)

-- Machines are wound forward, so that many batches fit into a short test.
local function wind(list, item, amount, found)
  for _, m in pairs(list) do
    m.energy = m.electric_buffer_size
    local got = m.get_output_inventory()
    if not got.is_empty() then
      for _, stack in pairs(got.get_contents()) do if is_trace[stack.name] then found[stack.name] = (found[stack.name] or 0) + stack.count end end
      got.clear()
    end
    if m.is_crafting() then m.crafting_progress = 0.9999 end
    m.insert{name = item, count = amount}
  end
end
script.on_nth_tick(2, function(e)
  local t = storage.t
  if e.tick < 4000 and e.tick > 0 then wind(t.ore, "ds-crushed-hematite", 20, t.found) end
  if e.tick < 400 and e.tick > 0 then t.lucky = t.lucky or {} wind(t.residue, "ds-residue", 200, t.lucky) end
  if e.tick == 1200 or e.tick == 3000 then for _, r in pairs(storage.lines) do r.spin.get_output_inventory().insert{name = "ds-titanium", count = e.tick == 1200 and 1 or 6} end end
  if e.tick == 7800 then for _, r in pairs(storage.lines) do r.early = r.furnace.products_finished end end
  if e.tick == 2000 or e.tick == 3000 then storage.lines[1][e.tick] = storage.lines[1].furnace.products_finished end
end)
script.on_nth_tick(400, function(e)
  local t = storage.t
  if e.tick == 400 then for _, m in pairs(t.residue) do for _, stack in pairs(m.get_output_inventory().get_contents()) do t.lucky[stack.name] = (t.lucky[stack.name] or 0) + stack.count end t.runs = (t.runs or 0) + m.products_finished m.disabled_by_script = true end end
  if e.tick == 4000 then
    local crafts, found, seen = 0, 0, 0
    for _, m in pairs(t.ore) do crafts = crafts + m.products_finished m.disabled_by_script = true end
    for _, count in pairs(t.found) do found, seen = found + count, seen + 1 end
    local expected = crafts * 0.0011
    out("ore gives a trace about as often as it should", expected > 80 and math.abs(found - expected) < 4 * math.sqrt(expected), string.format("%d in %d runs, %.0f expected, %d kinds", found, crafts, expected, seen))
    out("and not always the same", seen >= 10, serpent.line(t.found))
    local drawn, different = 0, 0
    for _, count in pairs(t.lucky) do drawn, different = drawn + count, different + 1 end
    out("100 residue always give exactly one", drawn == t.runs and t.runs > 1000, drawn .. " from " .. t.runs)
    out("any of the 19", different == 19, serpent.line(t.lucky))
  end
  if e.tick == END then
    local stuck, sorted = storage.lines[1], storage.lines[2]
    out("a single trace at the end of a belt does not stop it yet", stuck[3000] > stuck[2000] + 3, stuck[2000] .. " then " .. stuck[3000])
    out("a few unsorted ones do", stuck.furnace.products_finished == stuck.early and stuck.furnace.products_finished > 5, stuck.early .. " then " .. stuck.furnace.products_finished)
    out("with a filter it runs on", sorted.furnace.products_finished > sorted.early + 5, sorted.early .. " then " .. sorted.furnace.products_finished)
    out("the traces wait in their chest", sorted.box.get_inventory(1).get_item_count("ds-titanium") == 7, serpent.line(sorted.box.get_inventory(1).get_contents()))
    L.done()
  end
end)
