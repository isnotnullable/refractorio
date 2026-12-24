-- Show voltage in the tooltips of poles and machines.
local shared = require("shared")
local recycling = require("__recycler__.recycling")

-- Recycling returns what the changed recipes really use. Where a recipe without a metal exists too, that metal is
-- never returned; otherwise recycling would make it from nothing.
local recycled =
{
  ["battery"] = false, ["substation"] = false, ["flying-robot-frame"] = false, ["nuclear-reactor"] = false, ["fusion-reactor"] = false,
  ["speed-module"] = false, ["productivity-module"] = false, ["efficiency-module"] = false, ["quality-module"] = false,
  ["advanced-circuit"] = "ds-lead-plate", ["ds-radiator"] = "ds-aluminium-plate"
}
local unlocks = data.raw.technology["recycling"].effects
for name, left_out in pairs(recycled) do
  local source = data.raw.recipe[name] and table.deepcopy(data.raw.recipe[name])
  if source and data.raw.recipe[name .. "-recycling"] then
    for index = #source.ingredients, 1, -1 do
      if source.ingredients[index].name == left_out then table.remove(source.ingredients, index) end
    end
    local count = #unlocks
    recycling.generate_recycling_recipe(source)
    while #unlocks > count do table.remove(unlocks) end -- already unlocked by the recipe it replaces
  end
end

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
  for _, kind in pairs({"assembling-machine", "furnace", "mining-drill", "lab", "beacon", "radar", "rocket-silo"}) do
    local machine = data.raw[kind][name]
    if machine then add_field(machine, text) end
  end
end

for name, transformer in pairs(shared.transformers) do
  add_field(data.raw["power-switch"][name], tier_text(transformer.low, transformer.high))
end
