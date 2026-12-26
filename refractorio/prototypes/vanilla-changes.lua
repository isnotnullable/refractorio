-- Changes to vanilla recipes and technologies.

local shared = require("shared")

local function add_ingredient(recipe, name, amount)
  table.insert(data.raw.recipe[recipe].ingredients, {type = "item", name = name, amount = amount})
end
local function remove_ingredient(recipe, name)
  local ingredients = data.raw.recipe[recipe].ingredients
  for index = #ingredients, 1, -1 do
    if ingredients[index].name == name then table.remove(ingredients, index) end
  end
end
local function add_result(recipe, name, amount, chance)
  table.insert(data.raw.recipe[recipe].results, {type = "item", name = name, amount = amount, independent_probability = chance})
end
local function needs(technology, prerequisite)
  local t = data.raw.technology[technology]
  t.prerequisites = t.prerequisites or {}
  for _, existing in pairs(t.prerequisites) do if existing == prerequisite then return end end
  table.insert(t.prerequisites, prerequisite)
end

-- Lead-acid batteries, solder, gold contacts, silver busbars, aluminium airframes.
remove_ingredient("battery", "iron-plate")
add_ingredient("battery", "ds-lead-plate", 1)
add_ingredient("processing-unit", "ds-gold", 1)
add_ingredient("advanced-circuit", "ds-lead-plate", 1)
add_ingredient("substation", "ds-silver", 2)
add_ingredient("substation", "ds-aluminium-plate", 4)
for _, module in pairs({"speed-module", "productivity-module", "efficiency-module", "quality-module"}) do
  if data.raw.recipe[module] then add_ingredient(module, "ds-silver", 1) end
end
add_ingredient("flying-robot-frame", "ds-aluminium-plate", 2)
add_ingredient("low-density-structure", "ds-aluminium-plate", 5)
add_ingredient("casting-low-density-structure", "ds-aluminium-plate", 5)
add_ingredient("nuclear-reactor", "ds-lead-plate", 200)
add_ingredient("fusion-reactor", "ds-platinum-group-metals", 50)

-- Asteroids carry what real ones do. Platinum group metals come only from space.
add_result("advanced-metallic-asteroid-crushing", "ds-platinum-group-metals", 1, 0.1)
add_result("advanced-carbonic-asteroid-crushing", "ice", 1)
add_result("advanced-oxide-asteroid-crushing", "ds-olivine", 2)

-- Spent fuel holds a little promethium-147. It decays by itself, so it can never block the line for good.
add_result("nuclear-fuel-reprocessing", "ds-promethium-147", 1, 0.25)
table.insert(data.raw.technology["promethium-science-pack"].effects,
  {type = "unlock-recipe", recipe = "ds-promethium-science-pack-from-fission"})

-- Medium voltage arrives with medium and big poles. High voltage has its own technology.
table.insert(data.raw.technology["electric-energy-distribution-1"].effects, {type = "unlock-recipe", recipe = "ds-transformer-mv"})
for _, technology in pairs({"uranium-processing", "automation-3", "effect-transmission", "electric-energy-distribution-2"}) do
  needs(technology, "ds-high-voltage")
end
for _, technology in pairs({"automation-2", "oil-processing", "uranium-processing", "advanced-material-processing-2"}) do
  needs(technology, "electric-energy-distribution-1")
end

table.insert(data.raw.technology["processing-unit"].effects, {type = "unlock-recipe", recipe = "ds-improvised-processing-unit"})
table.insert(data.raw.technology["advanced-circuit"].effects, {type = "unlock-recipe", recipe = "ds-improvised-advanced-circuit"})
table.insert(data.raw.technology["low-density-structure"].effects, {type = "unlock-recipe", recipe = "ds-improvised-low-density-structure"})

needs("advanced-circuit", "ds-ore-washing")
needs("concrete", "ds-ore-washing") -- iron ore for it comes out of the washer
needs("processing-unit", "ds-ore-centrifuging")
needs("electric-energy-distribution-2", "ds-ore-washing")
needs("robotics", "ds-electrolysis")
needs("low-density-structure", "ds-electrolysis")
needs("planet-discovery-vulcanus", "ds-space-thermal-control")
needs("planet-discovery-fulgora", "ds-space-thermal-control")

-- Lava is free and endless, so the calcite that fluxes it carries the mining cost.
-- 20 calcite makes 25 plates, or about 56 with the foundry's built-in bonus on both steps.
for _, recipe in pairs({"molten-iron-from-lava", "molten-copper-from-lava"}) do
  for _, ingredient in pairs(data.raw.recipe[recipe].ingredients) do
    if ingredient.name == "calcite" then ingredient.amount = 20 end
  end
end

-- Mining productivity stays endless, but each level adds less than the one before.
for level = 1, shared.mining_first_scripted_level - 1 do
  for _, effect in pairs(data.raw.technology["mining-productivity-" .. level].effects) do
    if effect.type == "mining-drill-productivity-bonus" then effect.modifier = shared.mining_gain(level) end
  end
end
-- An endless technology has one fixed effect for all its levels, so scripts/productivity.lua applies this one.
data.raw.technology["mining-productivity-3"].effects =
{
  {
    type = "nothing",
    icons = {{icon = "__base__/graphics/technology/mining-productivity.png", icon_size = 256}},
    effect_description = {"ds-tooltip.mining-productivity"}
  }
}
