-- Runs last. Drilling mud fits the deep drill only, so everything else with module slots lists the categories it takes.
-- And the lutetium lab takes whatever the ordinary lab takes, also packs that other mods added.
local categories = {}
for name in pairs(data.raw["module-category"]) do if name ~= "ds-drilling-mud" then categories[#categories + 1] = name end end
table.sort(categories)
for _, kind in pairs({"assembling-machine", "furnace", "rocket-silo", "lab", "mining-drill", "beacon", "agricultural-tower"}) do
  for name, machine in pairs(data.raw[kind] or {}) do
    if name ~= "ds-deep-drill" and not machine.allowed_module_categories then machine.allowed_module_categories = table.deepcopy(categories) end
  end
end
local lab = data.raw.lab["ds-lutetium-lab"]
if lab then lab.inputs = table.deepcopy(data.raw.lab.lab.inputs) end
