-- ticks: 9100
-- beyond
-- The periodic table window on a stand-in screen, the tiles that light up, and the accelerator.
local L = require("lib")
local out, mk = L.out, L.mk
local table_part = require("__refractorio__/scripts/table")
local shared = require("__refractorio__/shared")
local function lit() return remote.call("refractorio", "elements_made", "player") end
local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
-- Takes what the game's own elements take, and records it.
local function element(spec)
  local self = {children = {}, style = {}, valid = true}
  for k, v in pairs(spec) do if k ~= "style" then self[k] = v end end
  self.add = function(child) local c = element(child) c.parent = self self.children[#self.children + 1] = c if child.name then self[child.name] = c end return c end
  self.clear = function() self.children = {} end
  self.destroy = function() self.parent[self.name] = nil end
  return self
end
script.on_init(function()
  storage.t = {} local t = storage.t
  local force = game.forces.player
  out("nothing is lit at the start", count(lit()) == 0, count(lit()))
  force.research_all_technologies()
  local s = L.lab(400)
  for _, entry in pairs(shared.discoveries) do force.technologies["ds-discovered-" .. entry[1]].researched = false end
  force.reset_technology_effects()
  t.machines = {}
  for index, entry in ipairs(shared.discoveries) do
    local x, y = (index % 6) * 40 - 100, math.floor(index / 6) * 40 - 60
    L.src(s, x + 6, y + 5, 2e9) mk(s, "ds-ultra-high-substation", x + 6, y)
    local m = mk(s, "ds-particle-accelerator", x, y)
    local recipe = "ds-discover-" .. entry[1]
    m.set_recipe(recipe)
    for _, i in pairs(prototypes.recipe[recipe].ingredients) do if i.type == "item" then m.insert{name = i.name, count = i.amount * 2} else m.insert_fluid{name = i.name, amount = 900} end end
    t.machines[entry[1]] = m
  end
  for _, pole in pairs(s.find_entities_filtered{type = "electric-pole"}) do pole.get_wire_connector(L.C.pole_copper, true).disconnect_all() end
  local weak = mk(s, "ds-particle-accelerator", -150, 60) mk(s, "substation", -144, 60) L.src(s, -144, 65) t.weak = weak
  -- An electric furnace's worth of iron, and the statistics of a hand-fed zinc plate
  force.get_item_production_statistics(s).on_flow("ds-zinc", 5)
  force.get_fluid_production_statistics(s).on_flow("ds-helium", 5)
  force.get_item_production_statistics(s).on_flow("ds-radium", 1)
  force.get_item_production_statistics(s).on_flow("ds-lead-plate", -5)
end)
script.on_event(defines.events.on_tick, function(e)
  local t = storage.t
  local force = game.forces.player
  if e.tick == 120 then
    local l = lit()
    out("made elements light up", l.zinc and l.helium and l.radium and l.radon and count(l) == 4, serpent.line(l))
    local screen, toggled = element{type = "screen"}, nil
    local player = {gui = {screen = screen}, force = force, set_shortcut_toggled = function(_, on) toggled = on end}
    storage.table = {lit = {[force.index] = l}} -- the test mod has a storage of its own
    table_part.open(player)
    local body = screen["ds-element-window"].body
    local tiles, green = 0, 0
    for _, tile in pairs(body.grid.children) do if tile.type == "button" then tiles = tiles + 1 if tile.style.font_color[1] == 1 then green = green + 1 end end end
    out("the window has 118 tiles in 9 rows", tiles == 118 and #body.grid.children == 162, tiles) out("four are lit", green == 4, green) out("the button is on", toggled == true, "")
    table_part.close(player) out("and it closes", screen["ds-element-window"] == nil and toggled == false, "")
    out("used ones do not", not l.lead, "")
    out("the accelerator needs ultra-high voltage", t.weak.disabled_by_script, "")
    out("it draws 900 MW", math.abs(t.machines.oganesson.prototype.get_max_energy_usage() * 60 / 9e8 - 1) < 0.01, "")
  end
  if e.tick == 3600 then out("no discovery before its time", not force.technologies["ds-discovered-astatine"].researched and t.machines.astatine.crafting_progress > 0.2, t.machines.astatine.crafting_progress) end
  if e.tick == 7500 then
    out("astatine after two minutes", force.technologies["ds-discovered-astatine"].researched and lit().astatine, "") out("oganesson not yet", not force.technologies["ds-discovered-oganesson"].researched, "")
    out("a discovery is made once", not force.recipes["ds-discover-astatine"].enabled, "")
    force.reset_technology_effects() out("also after a reset", not force.recipes["ds-discover-astatine"].enabled, "") out("the others stay open", force.recipes["ds-discover-oganesson"].enabled, "")
    for _, m in pairs(t.machines) do if m.crafting_progress > 0 then m.crafting_progress = 0.97 end end
  end
  if e.tick == 9000 then
    local missing = {} for _, entry in pairs(shared.discoveries) do if not force.technologies["ds-discovered-" .. entry[1]].researched then missing[#missing + 1] = entry[1] end end
    out("all 21 can be discovered", #missing == 0, serpent.line(missing))
    out("the rest of the table waits", count(lit()) == 25, count(lit()))
    L.done()
  end
end)
