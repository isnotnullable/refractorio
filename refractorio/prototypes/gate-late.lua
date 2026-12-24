-- The productivity of a dimension works on every recipe, even on those that take no productivity modules. Where that would
-- make something from nothing, the results are exempt: recycling, barrels, cooling fluoroketone, and recipes that return what goes in.
-- At home nothing changes, because no machine with a bonus of its own makes any of these.
local function exempt(results)
  for _, result in pairs(results or {}) do
    result.ignored_by_productivity = math.max(result.ignored_by_productivity or 0, math.ceil((result.amount or result.amount_max or 0) + (result.extra_count_fraction or 0)))
  end
end
for name, recipe in pairs(data.raw.recipe) do
  local groups = {}
  for _, category in pairs(recipe.categories or {recipe.category or "crafting"}) do groups[category] = true end
  local barrel = false
  for _, list in pairs({recipe.ingredients or {}, recipe.results or {}}) do for _, part in pairs(list) do if part.name == "barrel" then barrel = true end end end
  if groups["recycling"] or groups["recycling-or-hand-crafting"] or barrel and #(recipe.ingredients or {}) + #(recipe.results or {}) == 3 or name == "fluoroketone-cooling" or name == "ds-vault-cooling" then
    exempt(recipe.results)
  elseif not recipe.allow_productivity then
    local input = {}
    for _, part in pairs(recipe.ingredients or {}) do input[part.name] = true end
    for _, result in pairs(recipe.results or {}) do if input[result.name] then exempt({result}) end end
  end
end

for _, kind in pairs({"rocket-silo", "cargo-landing-pad"}) do
  for _, entity in pairs(data.raw[kind]) do
    entity.surface_conditions = entity.surface_conditions or {}
    table.insert(entity.surface_conditions, {property = "ds-sky", min = 1})
  end
end
