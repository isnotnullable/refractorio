-- Show voltage in the tooltips of poles and machines.
local shared = require("shared")
local recycling = require("__recycler__.recycling")
require("prototypes.equipment-late")
require("prototypes.module-limits")

-- Recycling returns what the changed recipes really use. Where a recipe without a metal exists too, that metal is
-- never returned; otherwise recycling would make it from nothing.
local recycled =
{
  ["battery"] = false, ["substation"] = false, ["flying-robot-frame"] = false, ["nuclear-reactor"] = false, ["fusion-reactor"] = false,
  ["speed-module"] = false, ["productivity-module"] = false, ["efficiency-module"] = false, ["quality-module"] = false,
  ["advanced-circuit"] = "ds-lead-plate", ["ds-radiator"] = "ds-aluminium-plate", ["ds-nickel-cell"] = "ds-lanthanum"
}
-- Several recipes make these, and most take productivity. Recycling returns the least that any of them needs for one piece,
-- because at +300% it would otherwise give back more than went in.
local cheapest = {}
for _, name in pairs({"advanced-circuit", "electric-engine-unit", "low-density-structure", "processing-unit"}) do
  recycled[name], cheapest[name] = recycled[name] or false, {}
  for recipe_name, recipe in pairs(data.raw.recipe) do
    local result = recipe_name:find("^ds%-") and not recipe_name:find("%-recycling$") and #(recipe.results or {}) == 1 and recipe.results[1]
    if result and result.name == name then
      local uses = {}
      for _, ingredient in pairs(recipe.ingredients) do uses[ingredient.name] = ingredient.amount / result.amount end
      for _, ingredient in pairs(data.raw.recipe[name].ingredients) do
        cheapest[name][ingredient.name] = math.min(cheapest[name][ingredient.name] or ingredient.amount, uses[ingredient.name] or 0)
      end
    end
  end
end
local unlocks = data.raw.technology["recycling"].effects
for name, left_out in pairs(recycled) do
  local source = data.raw.recipe[name] and table.deepcopy(data.raw.recipe[name])
  if source and data.raw.recipe[name .. "-recycling"] then
    for index = #source.ingredients, 1, -1 do
      local ingredient = source.ingredients[index]
      if cheapest[name] then ingredient.amount = cheapest[name][ingredient.name] or ingredient.amount end
      if ingredient.name == left_out or ingredient.amount == 0 then table.remove(source.ingredients, index) end
    end
    local count = #unlocks
    recycling.generate_recycling_recipe(source)
    while #unlocks > count do table.remove(unlocks) end -- already unlocked by the recipe it replaces
  end
end

-- A trace of fluorine comes in a barrel, which can be emptied but not filled: fluorine still has to be used on Aquilo.
data.raw.recipe["fluorine-barrel"].hidden = true
local handling = data.raw.technology["fluid-handling"].effects
for index = #handling, 1, -1 do if handling[index].recipe == "fluorine-barrel" then table.remove(handling, index) end end

local function add_field(prototype, value)
  prototype.custom_tooltip_fields = prototype.custom_tooltip_fields or {}
  table.insert(prototype.custom_tooltip_fields, {name = {"ds-tooltip.voltage"}, value = value})
end

local function tier_text(low, high)
  if low == high then return {"ds-tier." .. shared.tier_keys[low]} end
  return {"ds-tooltip.voltage-range", {"ds-tier." .. shared.tier_keys[low]}, {"ds-tier." .. shared.tier_keys[high]}}
end

for name, tier in pairs(shared.pole_tiers) do
  local pole = data.raw["electric-pole"][name]
  if pole then add_field(pole, tier_text(tier, tier)) end
end

for name, lowest in pairs(shared.machine_tiers) do
  local text = tier_text(lowest, lowest)
  if lowest < #shared.tier_keys then text = {"ds-tooltip.voltage-or-higher", text} end
  for _, kind in pairs({"assembling-machine", "furnace", "mining-drill", "lab", "beacon", "radar", "rocket-silo", "electric-energy-interface"}) do
    local machine = data.raw[kind][name]
    if machine then add_field(machine, text) end
  end
end

for name, transformer in pairs(shared.transformers) do
  add_field(data.raw["power-switch"][name], tier_text(transformer.low, transformer.high))
end

-- The price of overclocking, on speed modules of other mods as well. A module that already costs more keeps its price.
for _, module in pairs(data.raw.module) do
  local effect = module.effect
  if module.category == "speed" and (effect.speed or 0) > 0 then
    effect.consumption = math.max(effect.consumption or 0, math.floor(effect.speed * shared.speed_power * 100 + 0.5) / 100)
  end
end

require("prototypes.gate-late")
require("prototypes.beyond")
