-- ticks: 6000
-- Voltage tiers 4 to 7: limits, burnout, towers that feed only what touches them, transformers and power cells.
local L = require("lib")
local out, mk = L.out, L.mk
local FIVE = defines.flow_precision_index.five_seconds
local function flow(pole, category, name)
  local st, w = pole.electric_network.parent_network.statistics, 0
  for n in pairs(category == "output" and st.output_counts or st.input_counts) do
    if not name or n == name then w = w + st.get_flow_count{name = n, category = category, precision_index = FIVE} * 60 end
  end
  return w
end
local function alive(list) local n = 0 for _, p in pairs(list) do if p.valid then n = n + 1 end end return n end
local tiers =
{
  {key = "ehv", pole = "ds-extra-high-tower", gap = 36, w = 500e6}, {key = "uhv", pole = "ds-ultra-high-tower", gap = 40, w = 1e9},
  {key = "sc", pole = "ds-superconducting-tower", gap = 44, w = 5e9}, {key = "nb", pole = "ds-niobium-tower", gap = 48, w = 20e9}
}
local transformers =
{
  {name = "ds-transformer-ehv", low = "ds-high-voltage-tower", high = "ds-extra-high-tower", w = 400e6, keep = 0.96},
  {name = "ds-transformer-uhv", low = "ds-extra-high-tower", high = "ds-ultra-high-tower", w = 1e9, keep = 0.96},
  {name = "ds-transformer-sc", low = "ds-ultra-high-tower", high = "ds-superconducting-tower", w = 2e9, keep = 0.98},
  {name = "ds-transformer-nb", low = "ds-superconducting-tower", high = "ds-niobium-tower", w = 10e9, keep = 1}
}
local cells =
{
  {key = "lead", gj = 1, mw = 2, wear = 0.05, rocket = 50}, {key = "nickel", gj = 5, mw = 5, wear = 0.02, rocket = 100}, {key = "lithium", gj = 25, mw = 20, wear = 0.005, rocket = 100}
}
local function line(s, y, spec, use)
  local g = {poles = {}, spec = spec}
  for i = 0, 7 do g.poles[#g.poles + 1] = mk(s, spec.pole, -200 + i * spec.gap, y) end
  g.src = L.src(s, -200, y - 2, use * 1.5) g.src.electric_buffer_size = use / 10 g.load = L.load(s, -200, y + 2, use)
  return g
end
script.on_init(function()
  storage.t = {} local t = storage.t
  game.forces.player.research_all_technologies()
  local s = L.lab() t.s = s
  t.at, t.over = {}, {}
  for i, spec in ipairs(tiers) do
    t.at[spec.key] = line(s, -230 + i * 20, spec, spec.w)
    t.over[spec.key] = line(s, -130 + i * 20, spec, spec.w * 1.05)
  end
  -- What a tower feeds: a lamp beside it, and one a tile further out
  t.near, t.far = {}, {}
  for i, spec in ipairs(tiers) do
    mk(s, spec.pole, i * 20, 0) L.src(s, i * 20 - 2, 0, 1e6)
    t.near[i], t.far[i] = mk(s, "small-lamp", i * 20 + 1.5, 0.5), mk(s, "small-lamp", i * 20 + 0.5, 2.5)
  end
  -- Neighbouring tiers stay apart, equal ones join
  t.pairs = {}
  for i = 1, 3 do t.pairs[i] = {mk(s, tiers[i].pole, -100 + i * 40, 20), mk(s, tiers[i + 1].pole, -90 + i * 40, 20)} L.wire(t.pairs[i][1], L.C.pole_copper, t.pairs[i][2], L.C.pole_copper) end
  t.sub = {mk(s, "ds-extra-high-substation", 100, 20), mk(s, "ds-extra-high-tower", 110, 20), mk(s, "ds-ultra-high-substation", 140, 20), mk(s, "ds-ultra-high-tower", 150, 20)}
  -- Transformers at full load
  for i, x in ipairs(transformers) do
    local y = 20 + i * 20
    x.p1, x.p2 = mk(s, x.low, -100, y), mk(s, x.high, -88, y)
    L.src(s, -100, y - 2, x.w * 2).electric_buffer_size = x.w / 5
    x.e = mk(s, x.name, -94, y) L.wire(x.e, L.C.power_switch_left_copper, x.p1, L.C.pole_copper) L.wire(x.e, L.C.power_switch_right_copper, x.p2, L.C.pole_copper)
    x.load = L.load(s, -88, y + 2, x.w * 1.5) x.load.energy = 0
  end
  t.x = transformers
  -- Upgrade in place
  t.up = {} for i = 0, 3 do t.up[i] = mk(s, "ds-extra-high-tower", i * 30, 130) end

  -- Cells. A charger at work, one of each cell, on a private source that is measured.
  t.cells = cells
  for i, c in ipairs(cells) do
    local y = 230 + i * 30
    c.pole = mk(s, "substation", -100, y) L.src(s, -100, y - 4, 200e6)
    c.charger = mk(s, "ds-cell-charger", -96, y) c.charger.set_recipe("ds-charged-" .. c.key .. "-cell") c.charger.insert{name = "ds-" .. c.key .. "-cell", count = 2}
    -- Generators, normal and legendary, on their own load
    c.gen, c.genpole = {}, {}
    for j, quality in ipairs({"normal", "legendary"}) do
      local x = -60 + j * 40
      c.genpole[j] = mk(s, "substation", x, y)
      c.gen[j] = mk(s, "ds-" .. c.key .. "-cell-generator", x + 5, y, {quality = quality})
      c.gen[j].insert{name = "ds-charged-" .. c.key .. "-cell", count = 3}
      L.load(s, x - 3, y, 200e6).energy = 0
    end
  end
  -- Quality, modules and beacons leave a charger alone
  t.fast = {} for j, quality in ipairs({"normal", "legendary"}) do
    local x = 40 + j * 20 mk(s, "substation", x, 164) L.src(s, x, 160, 200e6)
    local beacon = mk(s, "beacon", x, 170) beacon.insert{name = "speed-module-3", count = 2}
    t.fast[j] = mk(s, "ds-cell-charger", x + 4, 166, {quality = quality}) t.fast[j].set_recipe("ds-charged-lead-cell") t.fast[j].insert{name = "ds-lead-cell", count = 2}
  end
  -- A dimension's bonuses do not reach a charger either, and an empty cell comes back
  s.global_effect = {speed = 0.5, consumption = -0.5, productivity = 0.5}
  mk(s, "substation", 120, 164) t.back = mk(s, "ds-nickel-cell-generator", 125, 164) t.back.insert{name = "ds-charged-nickel-cell", count = 1, quality = "legendary"} L.load(s, 117, 164, 50e6)
  -- Generators work on every other kind of ground
  t.places = {}
  for _, name in pairs({"vulcanus", "gleba", "fulgora", "aquilo"}) do
    local p = game.planets[name].create_surface() p.request_to_generate_chunks({0, 0}, 1) p.force_generate_chunk_requests()
    local tiles = {} for x = -12, 12 do for y = -12, 12 do tiles[#tiles + 1] = {name = "concrete", position = {x, y}} end end p.set_tiles(tiles)
    for _, e in pairs(p.find_entities({{-12, -12}, {12, 12}})) do e.destroy() end
    t.places[name] = {ok = p.can_place_entity{name = "ds-lead-cell-generator", position = {0, 0}, force = "player"}, gen = mk(p, "ds-lead-cell-generator", 0, 0), fuel = 0}
    mk(p, "medium-electric-pole", 3, 0) t.places[name].gen.insert{name = "ds-charged-lead-cell", count = 1} t.places[name].load = L.load(p, 5, 0, 10e6) t.places[name].load.energy = 0
  end
  -- Wear: chargers whose work is pushed on by hand
  t.wear = {} for i, c in ipairs(cells) do t.wear[i] = {full = 0, done = 0, m = {}}
    for j = 1, 40 do local m = mk(s, "ds-cell-charger", -200 + j * 4, ({366, 373, 376})[i]) m.set_recipe("ds-charged-" .. c.key .. "-cell") t.wear[i].m[j] = m end end
  t.wearpoles = {} for x = -198, -30, 16 do t.wearpoles[#t.wearpoles + 1] = mk(s, "substation", x, 370) end
  L.src(s, -202, 370, 60e9).electric_buffer_size = 2e10
end)
script.on_event(defines.events.on_tick, function(e)
  local t, k = storage.t, e.tick
  if k < 2000 then for i, w in pairs(t.wear) do for _, m in pairs(w.m) do
    local inv = m.get_output_inventory() local n = inv.get_item_count() if n > 0 then w.full = w.full + n inv.clear() end
    if m.get_inventory(defines.inventory.crafter_input).is_empty() then m.insert{name = "ds-" .. t.cells[i].key .. "-cell", count = 50} end
    if m.is_crafting() then m.crafting_progress = 0.99999 end
  end end end
  if k == 2000 then
    for i, w in pairs(t.wear) do
      local done = 0 for _, m in pairs(w.m) do done = done + m.products_finished end
      local c = t.cells[i] local lost = 1 - w.full / done local sigma = math.sqrt(c.wear * (1 - c.wear) / done)
      out(c.key .. " cells wear out", done > 5000 and math.abs(lost - c.wear) < 4 * sigma, string.format("%.2f%% of %d charges, meant %.1f%%", lost * 100, done, c.wear * 100))
    end
  end
  if k == 1200 then
    for key, g in pairs(t.at) do
      local w = flow(g.poles[1], "output") out(key .. " carries its limit", w > g.spec.w * 0.999 and w < g.spec.w * 1.01 and g.load.energy > 0, string.format("%.2f GW", w / 1e9))
      w = flow(t.over[key].poles[1], "output") out(key .. " overload is measured", w > g.spec.w * 1.045 and w < g.spec.w * 1.06, string.format("%.2f GW", w / 1e9))
    end
    for i, spec in ipairs(tiers) do
      out(spec.key .. " feeds what touches the tower", t.near[i].energy > 0, "") if spec.w > 1e9 then out(spec.key .. " feeds nothing a tile away", t.far[i].energy == 0, "") end
    end
    for i, p in pairs(t.pairs) do out("tiers " .. i + 3 .. " and " .. i + 4 .. " do not join", p[1].electric_network.id ~= p[2].electric_network.id, "") end
    out("substations join their towers", t.sub[1].electric_network.id == t.sub[2].electric_network.id and t.sub[3].electric_network.id == t.sub[4].electric_network.id, "")
    for _, x in pairs(t.x) do
      local a, b = flow(x.p1, "input", x.name .. "-input"), flow(x.p2, "output", x.name .. "-output")
      out(x.name .. " carries its rating", math.abs(a / x.w - 1) < 0.02, string.format("%.0f MW in", a / 1e6))
      out(x.name .. " keeps " .. x.keep, math.abs(b / a - x.keep) < 0.004, string.format("%.4f", b / a))
    end
    for i = 0, 3 do t.up[i] = t.s.create_entity{name = "ds-niobium-tower", position = t.up[i].position, force = "player", fast_replace = true, spill = false, raise_built = true} end
    out("a line is upgraded in place", t.up[0].electric_network.id == t.up[3].electric_network.id, "")
    out("quality and beacons do not speed up a charger", math.abs(t.fast[1].crafting_progress - t.fast[2].crafting_progress) < 1e-4 and t.fast[1].crafting_speed == 1 and t.fast[2].crafting_speed == 1, t.fast[1].crafting_progress .. " " .. t.fast[2].crafting_progress)
    out("a charger takes no modules", t.fast[2].get_module_inventory() == nil or #t.fast[2].get_module_inventory() == 0, "")
    for name, p in pairs(t.places) do out("a cell generator runs on " .. name, p.ok and math.abs((1e9 - p.gen.burner.remaining_burning_fuel) / (1e9 / 500 * 20) - 1) < 0.02, (1e9 - p.gen.burner.remaining_burning_fuel) / 1e6 .. " MJ burnt in 20 s") end
    for _, c in pairs(t.cells) do
      out(c.key .. " cells per rocket", math.floor(1e6 / prototypes.item["ds-charged-" .. c.key .. "-cell"].weight + 0.5) == c.rocket and prototypes.item["ds-" .. c.key .. "-cell"].weight == 1e6 / c.rocket, 1e6 / prototypes.item["ds-charged-" .. c.key .. "-cell"].weight)
    end
  end
  if k == 300 then
    out("a better cell holds no more", t.back.burner.remaining_burning_fuel < 5e9 and t.back.burner.remaining_burning_fuel > 4.9e9, t.back.burner.remaining_burning_fuel)
    t.back.burner.remaining_burning_fuel = 1e6
  end
  if k == 400 then local back = t.back.burner.burnt_result_inventory out("the empty cell comes back", back.get_item_count{name = "ds-nickel-cell", quality = "legendary"} == 1, back.get_item_count()) end
  if k == 600 then for _, c in pairs(t.cells) do
    c.from = {}
    for j, g in ipairs(c.gen) do c.from[j] = {fuel = g.burner.remaining_burning_fuel, made = c.genpole[j].electric_network.parent_network.statistics.get_output_count{name = g.name, quality = g.quality.name}} end
    c.p0, c.e0, c.n0 = c.charger.crafting_progress + c.charger.products_finished, c.pole.electric_network.parent_network.statistics.get_input_count("ds-cell-charger"), 0
  end end
  if k == 1190 then for _, c in pairs(t.cells) do
    local progress = c.charger.crafting_progress + c.charger.products_finished - c.p0
    local used = (c.pole.electric_network.parent_network.statistics.get_input_count("ds-cell-charger") - c.e0) / progress -- joules for one cell
    for j, g in ipairs(c.gen) do
      local fuel = c.from[j].fuel - g.burner.remaining_burning_fuel
      local made = c.genpole[j].electric_network.parent_network.statistics.get_output_count{name = g.name, quality = g.quality.name} - c.from[j].made
      local trip = made / fuel * c.gj * 1e9 / used
      out(c.key .. " round trip, " .. g.quality.name, trip > 0.89 and trip < 0.92, string.format("%.1f%%: %.3f GJ in, %.4f of the fuel out, %.1f MW", trip * 100, used / 1e9, made / fuel, made / 590 * 60 / 1e6))
      if j == 1 then out(c.key .. " generator power", math.abs(made / 590 * 60 / 1e6 / c.mw - 1) < 0.01, "") end
    end
  end end
  if k == 4500 then
    for key, g in pairs(t.at) do out(key .. " at its limit loses nothing", alive(g.poles) == 8, alive(g.poles)) end
    for key, g in pairs(t.over) do out(key .. " 5% over loses a tower", alive(g.poles) == 7, alive(g.poles)) end
  end
  if k == 5000 then L.done() end
end)
