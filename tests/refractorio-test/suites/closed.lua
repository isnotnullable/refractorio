-- ticks: 700
-- The version players get: the gate can be built, and charging it and everything beyond it waits for 0.3.
local L = require("lib")
local out, mk = L.out, L.mk
local shared = require("__refractorio__/shared")
local elements = require("__refractorio__/elements")
local gui = require("__refractorio__/scripts/gate-gui")
local function call(name, ...) return remote.call("refractorio", "gate_" .. name, ...) end

script.on_init(function()
  local force = game.forces.player
  out("the switch is off", not shared.beyond, "")
  local open, count = {}, 0
  for name in pairs(shared.beyond_technologies) do
    local technology = force.technologies[name] count = count + 1
    if technology.enabled or not technology.prototype.hidden then open[#open + 1] = name end
  end
  out("thirteen technologies wait for 0.3", count == 13 and #open == 0, serpent.line(open))
  force.research_all_technologies()
  local researched = {} for name in pairs(shared.beyond_technologies) do if force.technologies[name].researched then researched[#researched + 1] = name end end
  out("they cannot be researched", #researched == 0, serpent.line(researched))
  local lost, leads = {}, {}
  for name, technology in pairs(prototypes.technology) do
    if not technology.hidden then
      for before in pairs(technology.prerequisites) do if shared.beyond_technologies[before] then leads[#leads + 1] = name end end
      for _, effect in pairs(technology.effects) do
        if effect.type == "unlock-recipe" and not effect.hidden and prototypes.recipe[effect.recipe].hidden and not effect.recipe:find("%-recycling$") then lost[#lost + 1] = effect.recipe end
      end
    end
  end
  out("no technology still leads through them", #leads == 0, serpent.line(leads)) out("no technology opens a hidden recipe", #lost == 0, serpent.line(lost))
  -- Everything that can be made is made of things that can be had.
  local bad = {}
  for name, recipe in pairs(force.recipes) do
    if name:find("^ds%-") and recipe.enabled and not recipe.hidden then
      for _, list in pairs{recipe.ingredients, recipe.products} do for _, part in pairs(list) do
        local prototype = part.type == "item" and prototypes.item[part.name] or part.type == "fluid" and prototypes.fluid[part.name]
        if prototype and prototype.hidden then bad[#bad + 1] = name .. ":" .. part.name end
      end end
    end
  end
  out("no open recipe uses or makes a hidden thing", #bad == 0, serpent.line(bad))
  local rare = {} for _, product in pairs(prototypes.recipe["ds-centrifuge-hematite"].products) do rare[product.name] = true end
  out("niobium, zirconium, thorium and plutonium come as traces", rare["ds-niobium"] and rare["ds-zirconium"] and rare["ds-thorium"] and rare["ds-plutonium"] and force.recipes["ds-centrifuge-hematite"].enabled, "")
  out("gate and bank capacitor can be made", force.recipes["ds-gate"].enabled and force.recipes["ds-bank-capacitor"].enabled, "")
  out("the feeder cannot", not force.recipes["ds-gate-feeder"].enabled and force.recipes["ds-gate-feeder"].hidden and prototypes.item["ds-gate-feeder"].hidden, "")
  out("lining, igniter and port cannot", not force.recipes["ds-gate-lining"].enabled and not force.recipes["ds-gate-igniter"].enabled and not force.recipes["ds-cargo-port"].enabled, "")
  local mixed, by = prototypes.recipe["ds-mixed-fuel-cell"], {}
  for name, technology in pairs(prototypes.technology) do for _, effect in pairs(technology.effects) do if effect.recipe == "ds-mixed-fuel-cell" then by[#by + 1] = name end end end
  out("plutonium has its fuel, with the isotopes", force.recipes["ds-mixed-fuel-cell"].enabled and not mixed.hidden and not prototypes.item["ds-plutonium"].hidden and #by == 1 and by[1] == "ds-isotopes", serpent.line(by))
  local seen = {}
  for _, entry in pairs(shared.discoveries) do
    local recipe = force.recipes["ds-discover-" .. entry[1]]
    if recipe.enabled or not recipe.hidden or not shared.beyond_elements[entry[1]] then seen[#seen + 1] = entry[1] end
  end
  out("the accelerator and its 21 discoveries wait too", #seen == 0 and #shared.discoveries == 21 and not force.recipes["ds-particle-accelerator"].enabled and prototypes.item["ds-particle-accelerator"].hidden and prototypes.entity["ds-particle-accelerator"].hidden, serpent.line(seen))
  -- What can be lit in this version: every element with an open recipe, mined or found
  local later = 0 for _, element in pairs(elements) do if shared.beyond_elements[element.key] then later = later + 1 end end
  out("the table can reach 94 of 118", later == 24, 118 - later)
  out("no upgrade leads to a hidden machine", prototypes.entity["ds-thruster-3"].next_upgrade == nil and prototypes.entity["ds-nuclear-reactor-3"].next_upgrade == nil, "")

  local s = L.lab(400) s.set_property("pressure", 20) s.set_property("gravity", 2)
  storage.gate_entity = mk(s, "ds-gate", 0, 0)
  mk(s, "ds-superconducting-tower", 20, 0) L.src(s, 20, 2, 6e9) storage.feeder = mk(s, "ds-gate-feeder", 17.5, 0.5)
end)
script.on_event(defines.events.on_tick, function(e)
  if e.tick ~= 660 then return end
  local g = storage.gate_entity
  local bank = call("state", "player").bank
  out("a feeder from before does not charge the gate", bank == 0 and call("state", "player").feed == 0, bank / 1e9 .. " GJ")
  out("it says so", storage.feeder.custom_status and storage.feeder.custom_status.label[1] == "ds-gate-status.waits", serpent.line(storage.feeder.custom_status))
  out("and draws nothing once it is full", storage.feeder.energy >= storage.feeder.electric_buffer_size * 0.999, storage.feeder.energy)
  call("set_bank", "player", 2e12)
  local ok, why = call("open", "player")
  out("a full gate does not open", not ok and why[1] == "ds-gate-reason.later" and call("state", "player").bank == 2e12 and #call("state", "player").order == 0, serpent.line(why))
  -- The window on a stand-in for the screen
  storage.gate = {forces = {[1] = call("state", "player")}, panels = {}, ports = {}, feeders = {}, deaths = {}, surplus = {}}
  local seen, buttons = {}, 0
  local function element(spec, parent)
    local self = {children = {}, style = {}, name = spec.name}
    if spec.type:find("button") or spec.type == "checkbox" then buttons = buttons + 1 end
    if type(spec.caption) == "table" then seen[spec.caption[1]] = true end
    function self.add(child) local new = element(child, self) self.children[#self.children + 1] = new return new end
    function self.clear() self.children = {} end
    function self.destroy() parent.children = {} end
    return setmetatable(self, {__index = function(_, key) for _, c in pairs(self.children) do if rawget(c, "name") == key then return c end end end})
  end
  local ran, fault = pcall(gui.open, {index = 1, gui = {relative = element({type = "frame"})}}, g)
  storage.gate = nil
  out("the window draws", ran, fault)
  out("it only says that charging comes with 0.3", seen["ds-gate-window.waiting"] and not seen["ds-gate-window.bank"], serpent.line(seen))
  out("and has no button that leads nowhere", buttons == 0, buttons)
  L.done()
end)
